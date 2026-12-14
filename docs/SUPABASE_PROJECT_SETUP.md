# SUPABASE_PROJECT_SETUP — دليل الإنشاء والتشغيل

> **توثيق فقط في AD09.** **لا مشروع سحابي يُنشأ الآن** (قرار المالك)؛ الإنشاء الفعلي في **AD26/AD31**.
> **مستودع عام:** لا مفتاح ولا `service_role` ولا URL مشروع حقيقي في هذا الملف.

---

## 1) ما يعمل الآن: الـstack المحلي في CI

| العنصر | القيمة | المصدر |
|---|---|---|
| Supabase CLI | **3.6.0** — مثبّت دقيقاً، **لا `latest`** | `ad09-scan.txt §B` |
| Node.js | **v26.14.0** | `ad09-scan.txt §A` |
| Docker | مطلوب لـ`supabase start` (`/usr/bin/docker`) | `ad09-scan.txt §A` |
| zod في Edge | **`npm:zod@4.6.7`** | `ad09-scan.txt §C` |

**تسلسل CI المخطّط (AD09.2/AD09.3):**
1. checkout · setup-node **26** · setup-cli **3.6.0** · `permissions: contents: read`.
2. `supabase start` — يشغل Postgres/GoTrue/PostgREST/Edge محلياً.
3. تطبيق المهاجرات **دون بذر** (الآلية تُثبَّت من `migration up --help` — بند B6).
4. إدراج صف `environment` **صراحةً** (`is_production=false`, `allow_seed=true`) ثم تشغيل `seed.sql`.
5. `create extension pgtap with schema extensions` ثم **`supabase test db`**.
6. **`supabase gen types typescript --local`** ⇒ ملف أنواع يُرفع **artifact** (AD09.3).

**لا `continue-on-error` على أي بوابة.** ولا مفتاح في السجلات.

---

## 2) تفعيل MFA — إلزامي وإلا aal2 غير قابل للوصول

**الحقيقة المتحققة:** TOTP مجاني ومُمكَّن على كل المشاريع افتراضياً، **لكن في `config.toml`**:

| المفتاح | الافتراضي | المطلوب |
|---|---|---|
| `[auth.mfa.totp] enroll_enabled` | **`false`** | **`true`** |
| `[auth.mfa.totp] verify_enabled` | **`false`** | **`true`** |
| `[auth.mfa] max_enrolled_factors` | `10` | يُترك 10 |

**بلا تفعيلهما لا يستطيع أي موظف بلوغ `aal2` ⇒ كل سياسة RESTRICTIVE ترفض كل شيء.** هذا **حاجز تشغيلي** لا تحسين.

**Phone MFA مدفوع ⇒ غير مستخدم** (HRD §1 #11).

**تدفق الموظف (واجهات متحققة):** `mfa.enroll({ factorType: 'totp' })` ⇒ `mfa.challenge` ⇒ `mfa.verify` ⇒ `mfa.getAuthenticatorAssuranceLevel()` يعيد `aal2`.
**التسجيل والنداء من `azib-admin` (AD07)** — لا واجهة في هذا المستودع.

---

## 3) الإنشاء اليدوي للمشروع السحابي (AD26/AD31 — لا الآن)

1. من لوحة Supabase: **New project** باسم مؤسسي، منطقة قريبة من السوق المستهدف.
2 . اختيار خطة **Free** أولاً؛ لا ميزة مدفوعة شرطاً في المسار الأساسي.
2. تسجيل **Project ref** (معرّف عام) في الوثائق — **لا مفتاح**.
3. **Authentication → Providers:** تفعيل Email؛ **MFA → TOTP مفعّل**؛ Phone MFA **معطّل**.
4. **API → Exposed schemas:** `public` فقط. **`private` ممنوع كشفها**؛ ومراجعة `pgrst.db_schemas`.
5. **Database → Extensions:** `pgcrypto` · `pg_trgm` · `unaccent`. **`pgtap` لا يُفعّل في إنتاج.**
6. **ربط المستودع:** `supabase link --project-ref <ref>` (يُنفّذه المالك محلياً).
7. **المهاجرات:** `supabase db push` بعد مراجعة كل ملف. **لا تعديل لمهاجرة منفَّذة.**
8. **البذر: لا يُشغَّل في الإنتاج إطلاقاً.** الحارس يرفضه، وصف `environment` لا يُدرج هناك.
9. **Edge Secrets:** `supabase secrets set …` — **المفتاح الخدمي هنا فقط**، لا في المستودع ولا في CI logs.
10. **النشر:** `supabase functions deploy invite-staff assign-role verify-audit-chain`.

---

## 4) إدارة الأسرار

| السر | المكان | ممنوع في |
|---|---|---|
| `service_role` key | **Edge Secrets / GitHub Secrets** | المستودع · الوثائق · حزمة العميل · السجلات |
| `anon` key | متغير عام للعميل | — (عام بالتصميم) |
| كلمة قاعدة البيانات | Secrets | المستودع |
| رمز دعوة | **`token_hash` فقط في القاعدة** | أي تخزين للرمز الخام |

**`.env.example` (AD09.2) عام فقط** ولا يحتوي أي قيمة سرّية.
**`invite-staff` يستعمل المفتاح الخدمي بلا تمرير JWT المستخدم** — وإلا جرى تحت RLS المستخدم وفشل الإنشاء.

---

## 5) ما لا نفعله في AD09

- **لا إنشاء مشروع سحابي** ولا `link` ولا `db push` ولا `secrets set`.
- **لا `service_role` في أي ملف** ولا في مثال.
- **لا كشف سكيما `private`**.
- **لا `pgtap` في مهاجرة إنتاج**.
- **لا تشغيل بذرة في إنتاج**.
- **لا `FORCE RLS` على `staff_role_assignments`**.

---

## 6) بنود تحقق متبقية

| # | البند | يحجب |
|---|---|---|
| B5 | مفاتيح `config.toml` الفعلية (`[db.seed]` · `[api] schemas`) من CLI 3.6.0 | AD09.2 |
| B6 | `supabase migration up --help` (تطبيق بلا بذر) | AD09.2 |
| B7 | Admin API لدعوة مستخدم (`inviteUserByEmail` مقابل `generateLink`) | **AD09.3** |
