# SUPABASE_PROJECT_SETUP — التهيئة والتشغيل

> **توثيق فقط في AD09.** **لا مشروع سحابي يُنشأ الآن**؛ الإنشاء الفعلي في **AD26/AD31**.
> **مستودع عام:** لا مفتاح ولا `service_role` ولا URL مشروع حقيقي في هذا الملف.

---

## 1) ما يعمل الآن: الـstack المحلي في CI

| العنصر | القيمة | المصدر |
|---|---|---|
| Supabase CLI | **3.6.0** — مثبّت دقيقاً، **لا `latest`** | `ad09-scan.txt` + `db-tests.yml` |
| Node.js | **v26.14.0** | `ad09-scan.txt` |
| Deno (CI) | **`v2.x`** (`denoland/setup-deno@v2`) | `db-tests.yml` |
| Docker | مطلوب لـ`supabase start` | `ad09-scan.txt` |
| zod في Edge | **`npm:zod@4.6.7`** | `ad09-scan.txt` |
| supabase-js في Edge | **`npm:@supabase/supabase-js@2.120.1`** | `.d.ts` للحزمة المثبتة |

### 🔴 التهيئة `config.jsonc` — لا `config.toml`

**CLI 3.6.0 يولّد `config.jsonc`.** استُخدم المولَّد من `supabase init` بعد ضبط:

| المفتاح | القيمة | السبب |
|---|---|---|
| `project_id` | `azib-backend` | معرّف محلي |
| `api.auto_expose_new_tables` | **`false`** | لا كشف تلقائي لأي جدول جديد |
| `[api]` schemas | `public` فقط | **`private` ممنوع كشفها** (وكذلك `pgrst.db_schemas`) |
| **`[auth.mfa.totp] enroll_enabled`** | **`true`** | **افتراضه `false`** ⇒ بلا تفعيله **aal2 غير قابل للوصول** |
| **`[auth.mfa.totp] verify_enabled`** | **`true`** | بدونه كل سياسة RESTRICTIVE ترفض كل شيء |
| `[auth.mfa] max_enrolled_factors` | `10` (الافتراضي) | يُترك |
| **`db.seed.enabled`** | **`false`** | `supabase start` كان سيبذر افتراضياً |
| `db.seed.sql_paths` | `["./seed.sql"]` | البذر يُمرَّر صراحةً في CI |

### تسلسل CI (workflow واحد)

1. checkout · setup-node (`.nvmrc`) · setup-cli **3.6.0** · `permissions: contents: read`.
2. clone `azib-contracts` عند **`v0.1.0`** · `npm ci` فيها (`prepare` يبني `dist`).
3. **`sync-contracts.mjs` + `check-contracts-vendor.mjs`** ⇒ 10 وحدات + checksum.
4. **`denoland/setup-deno@v2` (`v2.x`) ثم `deno check` للدوال الثلاث** — **الفحص الرخيص قبل Docker**.
5. **`generate-seed.mjs`** ⇒ `0002_enums.sql` + `seed.sql`.
6. `supabase stop || true` ثم **`supabase start`** — **المخرجات محجوبة عند النجاح ومُفلترة عند الفشل** (تطبع مفاتيح محلية).
7. **اختبار سلبي:** `db reset --sql-paths seed.sql` **يجب أن يفشل** + **`grep "seed refused"`** ⇒ يفشل CI على أي سبب آخر.
8. **`db reset --sql-paths ci/environment.sql --sql-paths seed.sql`** ⇒ مهاجرات + بذر.
9. **`supabase test db`** ⇒ 15 ملفاً / 53 توكيداً.
10. **`supabase gen types typescript --local > build/database.types.ts`** ⇒ **artifact**.

**`concurrency: cancel-in-progress: true`** · **لا `continue-on-error` على أي بوابة**.

---

## 2) MFA — إلزامي وإلا aal2 غير قابل للوصول

**TOTP مجاني ومُمكَّن على كل المشاريع افتراضياً**، لكن **مفتاحَي `config` افتراضهما `false`** ⇒ تفعيلهما صراحةً حاجز تشغيلي لا تحسين.

**تدفق الموظف:** `mfa.enroll({ factorType:'totp' })` ⇒ `mfa.challenge` ⇒ `mfa.verify` ⇒ `mfa.getAuthenticatorAssuranceLevel()` = `aal2`.
**التسجيل والنداء من `azib-admin` (AD07)** — لا واجهة هنا. **Phone MFA مدفوع ⇒ معطّل.**

---

## 3) الإنشاء اليدوي للمشروع السحابي (AD26/AD31 — لا الآن)

1. من لوحة Supabase: **New project** باسم مؤسسي، منطقة قريبة من السوق المستهدف.
2. خطة **Free** أولاً؛ لا ميزة مدفوعة شرطاً في المسار الأساسي.
3. تسجيل **Project ref** (معرّف عام) في الوثائق — **لا مفتاح**.
4. **Authentication:** تفعيل Email · **MFA → TOTP مفعّل** · Phone MFA **معطّل**.
5. **API:** Exposed schemas = `public` فقط · **`private` ممنوع** · مراجعة `pgrst.db_schemas` · **`auto_expose_new_tables=false`**.
6. **Extensions:** `pgcrypto` · `pg_trgm` · `unaccent`. **`pgtap` لا يُفعّل في إنتاج.**
7. `supabase link --project-ref <ref>` (ينفّذه المالك).
8. **`supabase db push`** بعد مراجعة كل ملف من الـ16. **لا تعديل لمهاجرة منفَّذة** — جديدة دائماً.
9. **البذر: لا يُشغَّل في الإنتاج إطلاقاً.** الحارس يرفضه، وصف `environment` لا يُدرج هناك.
10. **Edge Secrets:** `supabase secrets set …` — **المفتاح الخدمي هنا فقط**.
11. **النشر:** `supabase functions deploy invite-staff assign-role verify-audit-chain`.
12. **`additional_redirect_urls`** قبل أي `redirectTo` في الدعوات (مؤجّل من AD09).

---

## 4) إدارة الأسرار

| السر | المكان | ممنوع في |
|---|---|---|
| `service_role` key | **Edge Secrets / GitHub Secrets** | المستودع · الوثائق · حزمة العميل · **سجلات CI** |
| `anon` key | متغير عام للعميل | — (عام بالتصميم) |
| كلمة قاعدة البيانات | Secrets | المستودع |
| رمز الدعوة | **`token_hash` فقط في القاعدة** | أي تخزين للرمز الخام |
| `action_link` / `email_otp` | **تُعاد مرة للمستدعي المخوّل** | التسجيل · التخزين |

**`.env.example` عام فقط** (`SUPABASE_PROJECT_REF` · `SUPABASE_URL`).
**`invite-staff` عميلان:** عميل المستخدم للتحقق عبر `my_*`، ثم **عميل خدمي بلا تمرير JWT المستخدم** للإنشاء.

---

## 5) ما لا نفعله في AD09

- **لا إنشاء مشروع سحابي** ولا `link` ولا `db push` ولا `secrets set`.
- **لا `service_role` في أي ملف** ولا في مثال ولا في سجل.
- **لا كشف سكيما `private`** · **لا `pgtap` في مهاجرة إنتاج**.
- **لا تشغيل بذرة في إنتاج** · **لا `FORCE RLS` على `staff_role_assignments`**.
- **لا تعطيل ضابط سلسلة توريد** (npm `allow-git` / Deno dependency age).
- **لا استدعاء HTTP للدوال** — typecheck فقط في AD09.
