# SUPABASE_PROJECT_SETUP — التهيئة والتشغيل

> **توثيق فقط.** **لا مشروع سحابي يُنشأ الآن**؛ الإنشاء الفعلي في **AD26/AD31**.
> **مستودع عام:** لا مفتاح ولا `service_role` ولا URL مشروع حقيقي في هذا الملف.

---

## 1) ما يعمل الآن: الـstack المحلي في CI

| العنصر | القيمة | المصدر |
|---|---|---|
| Supabase CLI | **3.6.0** — مثبّت دقيقاً، **لا `latest`** | `db-tests.yml` |
| Node.js | **v26.14.0** | `ad09-scan.txt` |
| Deno (CI) | **`v2.x`** (`denoland/setup-deno@v2`) | `db-tests.yml` |
| Postgres | **17.12.0.006** (`major_version=17`) | سجل CI + `config.jsonc` |
| zod في Edge | **`npm:zod@4.6.7`** | `deno.json` |
| supabase-js في Edge | **`npm:@supabase/supabase-js@2.120.1`** | `deno.json` |

> **إشعار CLI v3.7.0 ظهر في السجلات — والمثبّت يبقى 3.6.0.** لا ترقية الآن.

### التهيئة `config.jsonc` — لا `config.toml`

| المفتاح | القيمة | السبب |
|---|---|---|
| `project_id` | `azib-backend` | معرّف محلي |
| `api.auto_expose_new_tables` | **`false`** | لا كشف تلقائي لأي جدول جديد |
| `[api]` schemas | `public` فقط | **`private` ممنوع كشفها** (وكذلك `pgrst.db_schemas`) |
| **`[auth.mfa.totp] enroll_enabled/verify_enabled`** | **`true`** | **افتراضهما `false`** ⇒ بلا تفعيلهما **aal2 غير قابل للوصول** |
| `[auth.mfa] max_enrolled_factors` | `10` (الافتراضي) | يُترك |
| **`db.seed.enabled`** | **`false`** | `supabase start` كان سيبذر افتراضياً |
| `db.seed.sql_paths` | `["./seed.sql"]` | البذر يُمرَّر صراحةً في CI |
| **`[functions.*]` / cron** | **لا قسم cron** | **الجدولة مؤجّلة** — `expire-offers` قابلة للنداء ومُختبَرة مباشرة |

### تسلسل CI (workflow واحد)

1. checkout · setup-node (`.nvmrc`) · setup-cli **3.6.0** · `permissions: contents: read`.
2. clone `azib-contracts` عند **`v0.1.0`** · `npm ci` (`prepare` يبني `dist`).
3. **`sync-contracts.mjs` + `check-contracts-vendor.mjs`** ⇒ **الإغلاق الانتقالي: 18 مدخلاً ⇒ 28 وحدة (56 ملفاً)**.
4. **`denoland/setup-deno@v2` ثم `deno check` للدوال الإحدى عشرة** — الفحص الرخيص قبل Docker.
5. **`generate-seed.mjs`** ⇒ `0002_enums.sql` + `seed.sql`.
6. **`generate-layer1-enums.mjs`** ⇒ `0017_layer1_enums.sql`.
7. **`generate-layer1-part2.mjs`** ⇒ `0027_privacy_threshold.sql` + `0028_layer1_domain_enums.sql`.
8. `supabase stop || true` ثم **`supabase start`** — **المخرجات محجوبة عند النجاح ومُفلترة عند الفشل**.
9. **اختبار سلبي:** `db reset --sql-paths seed.sql` **يجب أن يفشل** + **`grep "seed refused"`**.
10. **`db reset --sql-paths ci/environment.sql --sql-paths seed.sql`** ⇒ **49 مهاجرة** + بذر.
11. **`supabase test db`** ⇒ **38 ملفاً / 175 توكيداً**.
12. **`supabase gen types typescript --local > build/database.types.ts`**.

**`concurrency: cancel-in-progress: true`** · **لا `continue-on-error` على أي بوابة**.

### الـartifacts الثلاثة

| الاسم | المحتوى |
|---|---|
| `database-types` | `build/database.types.ts` |
| `layer1-generated-migrations` | `0027_privacy_threshold.sql` · `0028_layer1_domain_enums.sql` |
| `contracts-vendor` | الشجرة المولَّدة + `manifest.json` |

> **المولَّدات تُلتزَم من الـartifact بعد أول تشغيل أخضر.** المولّد **يرفض الكتابة فوق مهاجرة قائمة** ويكشف الانحراف.

### الدوال الإحدى عشرة في `deno check`

`invite-staff` · `assign-role` · `verify-audit-chain` · `submit-application` · `create-donation-intent` · `payment-webhook` · `confirm-disbursement-received` · `validate-upload` · `expire-offers` · `export-user-data` · `delete-account`.

---

## 2) MFA — إلزامي وإلا aal2 غير قابل للوصول

**TOTP مجاني**، لكن **مفتاحَي `config` افتراضهما `false`** ⇒ تفعيلهما حاجز تشغيلي.
**تدفق الموظف:** `mfa.enroll({factorType:'totp'})` ⇒ `mfa.challenge` ⇒ `mfa.verify` ⇒ `getAuthenticatorAssuranceLevel()` = `aal2`.
**التسجيل والنداء من `azib-admin` (AD07).** **Phone MFA مدفوع ⇒ معطّل.**
**مستخدمو التطبيق على `aal1`** — الطبقة 1 لا تفرض aal2 (ADR-0014).

---

## 3) الإنشاء اليدوي للمشروع السحابي (AD26/AD31 — لا الآن)

1. **New project** باسم مؤسسي، منطقة قريبة من السوق المستهدف · خطة **Free** أولاً.
2. تسجيل **Project ref** (معرّف عام) — **لا مفتاح**.
3. **Authentication:** Email · **TOTP مفعّل** · Phone MFA معطّل.
4. **API:** Exposed schemas = `public` فقط · **`private` ممنوع** · `auto_expose_new_tables=false`.
5. **Extensions:** `pgcrypto` · `pg_trgm` · `unaccent`. **`pgtap` لا يُفعّل في إنتاج.**
6. `supabase link --project-ref <ref>` (ينفّذه المالك).
7. **`supabase db push`** بعد مراجعة كل ملف من الـ**49**. **لا تعديل لمهاجرة منفَّذة**.
8. **البذر: لا يُشغَّل في الإنتاج إطلاقاً.** الحارس يرفضه، وصف `environment` لا يُدرج هناك.
9. **Edge Secrets** (§4) ثم **`supabase functions deploy`** للدوال الإحدى عشرة.
10. **`additional_redirect_urls`** قبل أي `redirectTo` في الدعوات.
11. **Realtime:** التحقق من انتماء الجداول الـ32 إلى `supabase_realtime` (المهاجرات تفعله).
12. **Storage:** التحقق من الحاويات الخمس وسياساتها (المهاجرة `0041` تفعلها).
13. **الجدولة:** لا قسم cron في `config.jsonc` ⇒ **`expire-offers` تُنادى يدوياً/من مشغّل خارجي** حتى قرار الجدولة.

---

## 4) إدارة الأسرار

| السر | المكان | ممنوع في |
|---|---|---|
| `service_role` key | **Edge Secrets / GitHub Secrets** | المستودع · الوثائق · حزمة العميل · **سجلات CI** |
| **`AZIB_IDENTITY_PEPPER`** | Edge Secrets (**≥32 محرفاً**) | المستودع · أي سجل |
| **`AZIB_CRON_SECRET`** | Edge Secrets (**≥32 محرفاً**) | المستودع |
| **`AZIB_PAYMENT_WEBHOOK_SECRET`** + **`AZIB_PAYMENT_PROVIDER`** | Edge Secrets | المستودع |
| كلمة قاعدة البيانات | Secrets | المستودع |
| رمز الدعوة | **`token_hash` فقط في القاعدة** | أي تخزين للرمز الخام |
| `action_link` / `email_otp` | **تُعاد مرة للمستدعي المخوّل** | التسجيل · التخزين |
| **الهوية/الهاتف الخامّان** | **عابران في الطلب عبر TLS** | **أي تخزين أو تسجيل** |

**`.env.example` عام فقط.** **غياب أي سرّ ⇒ رفض صادق `503`** لا قيمة مُختلَقة.
**عميلان حيث يلزم:** عميل المستخدم للتحقق، ثم **عميل خدمي بلا تمرير JWT المستخدم**.

---

## 5) ما لا نفعله

- **لا إنشاء مشروع سحابي** ولا `link` ولا `db push` ولا `secrets set`.
- **لا `service_role` في أي ملف** ولا في مثال ولا في سجل.
- **لا كشف سكيما `private`** · **لا `pgtap` في مهاجرة إنتاج**.
- **لا تشغيل بذرة في إنتاج** · **لا FORCE RLS** على جدول تقرأه مساعدة DEFINER.
- **لا تعطيل ضابط سلسلة توريد** (npm `allow-git` / Deno dependency age).
- **لا استدعاء HTTP للدوال** — typecheck فقط حتى AD25/AD26.
- **لا فتح `audit_logs` ولا `system_settings`** — RPC ومنظور مقيّد فقط.
- **لا حذف نهائي للمهم** — أرشفة وإخفاء هوية وإبطال.
