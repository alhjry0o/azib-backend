# DEVELOPMENT_PROGRESS — حالة azib-backend

> الحالات: `Not Started` / `In Progress` / `Blocked` / `Done`.
> **Done** = تنفيذ + تحقق فعلي في CI + تحديث وثائق + تقرير صادق.
> **مستودع عام:** لا أسرار ولا بيانات حقيقية.

---

## جدول الأجزاء والمراحل المتشابكة

| # | المرحلة | الحالة | تاريخ | ملاحظات |
|---|---|---|---|---|
| **AD09.1** | Governance + Schema Design + Setup Guide | **Done (وثائق)** | 2026-12-09 | **7 ملفات** · 9 ADRs · ERD بـ13 جدولاً · **لا كود**. |
| **AD09.2** | Config · Migrations · Seed · CI | **Done** | 2026-12-17 | **`config.jsonc`** · 13 مهاجرة · `seed.sql` مولَّد · حارس fail-closed مُثبت سلبياً. |
| **AD09.3** | Vendor · Edge · pgTAP · Types artifact | **Done** | 2026-12-17 | **16 مهاجرة** · **15/53 pgTAP PASS** · `deno check` أخضر · vendor 10 وحدات · artifact أنواع. |
| **G6** | بوابة AD09 | **مُحقَّقة بالأدلة** | — | **الوسم `gate-G6` يضعه المالك بعد دمج هذا التوثيق**. |
| P18 (azib-mobile) | الطبقة 1 — جداول الموبايل | Not Started | — | **الصف التالي** · بعد `gate-G6`. |
| AD25 | الطبقة 2 + RLS/Edge النهائي | Not Started | — | جداول الإدارة · runtime للدوال · مصدر العلاقات لـCOI. |
| AD26 · AD31 | Connect · Deployment | Not Started | — | **إنشاء المشروع السحابي هنا** · أسرار في Secrets. |
| AD27 | Security | Not Started | — | يحجبه قرار الاحتفاظ. |

---

## قائمة تحقق AD09.1

- [x] `AGENT_RULES.md`: HRD · الطبقات الثلاث · 13 جدولاً · 16 قاعدة · **التصحيحات الخمسة** · حلقة العمل · DoD.
- [x] `PROJECT_CONTEXT.md` بتسعة أقسام · `DEVELOPMENT_PROGRESS.md` · `README.md`.
- [x] `docs/DECISIONS.md` بـ**ADR-0001…0009**.
- [x] `docs/DATABASE_SCHEMA.md`: ERD Mermaid · 13 جدولاً · enums · دوال · مصفوفة سياسات · مصفوفة منح · سلسلة · حارس · خريطة اختبارات.
- [x] `docs/SUPABASE_PROJECT_SETUP.md`: **توثيق فقط** — لا مشروع سحابي.
- [x] **الإصلاحات الستة:** تسريبات لغوية (`politique`/`默认`/`(م distinct مرتّب)`) · **`revoked_by`** في ERD التعيينات · **`created_at`** في ERD التدقيق · المرجع المكسور `(§1 #17)` ⇒ `(ADR-0003)` · **`staff_profiles` SELECT فقط** · **عميلان في `invite-staff`**.

---

## قائمة تحقق AD09.2

- [x] **`config.jsonc` من `supabase init` بـCLI 3.6.0** (لا `config.toml`): `project_id=azib-backend` · `api.auto_expose_new_tables=false` · **`[auth.mfa.totp] enroll_enabled/verify_enabled=true`** · `db.seed.enabled=false` · `sql_paths=["./seed.sql"]` · **`private` غير مكشوفة**.
- [x] `.gitignore` · `.nvmrc` · `.env.example` **عام فقط**.
- [x] **13 مهاجرة**: امتدادات (`pgcrypto`/`pg_trgm`/`unaccent`) + سكيما `private` · **enums مولَّدة** + محلية · **13 جدولاً** · دوال DEFINER · RLS + aal2 RESTRICTIVE · سياسات · منح · سلسلة · SoD · مناظير.
- [x] **`generate-seed.mjs`** يقرأ `dist` من clone شقيق ⇒ **`0002_enums.sql` + `seed.sql` ملتزَمان** · **12 دوراً · 152 صلاحية · 528 ربطاً · 5 قواعد SoD**.
- [x] **حارس البذر fail-closed** داخل SQL · صف `environment` **لا تُنشئه مهاجرة** · `ci/environment.sql` bootstrap منفصل.
- [x] **الإصلاحات:** **`FOREACH … IN ARRAY` بمتغيّر `tables text[]`** (لا `SELECT` مباشر) · **`grep "seed refused"`** في الاختبار السلبي · **حجب/فلترة مخرجات `supabase start`**.

---

## قائمة تحقق AD09.3

- [x] **`contracts-vendor` 10 وحدات + `manifest.json`** · `sync-contracts.mjs` بـ**`git tag --points-at HEAD`** · `check-contracts-vendor.mjs` checksum.
- [x] **`_shared/{contracts,schemas,clients,http,authorize}.ts` + `deno.json`** (`zod@4.6.7` · `@supabase/supabase-js@2.120.1`).
- [x] **الدوال الثلاث**: `invite-staff` (عميلان · `generateLink({type:'invite'})` · `hashed_token` كما هو · تعويض `deleteUser`) · `assign-role` (SoD قبل الكتابة + عميل المستخدم) · `verify-audit-chain` (RPC بـ`security invoker`).
- [x] **`deno check` أخضر** بعد انقضاء نافذة عمر التبعية — **لم يُعطّل ضابط Deno**.
- [x] **0014** مدة الدعوة 7 أيام كسياسة · **0015** حمولة مشتركة + `verify_audit_chain` · **0016** منح EXECUTE (**لم تُعدّل 0015**).
- [x] **15 ملف pgTAP / 53 توكيداً · Result: PASS**.
- [x] **`supabase gen types typescript --local`** ⇒ artifact.
- [x] **workflow واحد** (حُذف `db-pgtap.yml`) · `concurrency: cancel-in-progress` · `deno check` قبل Docker.

### الإصلاحات الـ11 في AD09.3
- [x] **12** `0000_pgtap_setup.sql`: منح USAGE/EXECUTE على سكيما `tests`.
- [x] **13** `0005_per_role_visibility.sql`: صف تدقيق قبل الحلقة · **جدول مؤقت + توكيدات عليا** (نتائج TAP تُهدر داخل `DO`).
- [x] **14** `0012_seed_guard.sql`: أُعيدت كتابته لأن CI يبذر البيئة **قبل** pgTAP.
- [x] **15** `0014_invitation_ttl_policy.sql`: أُزيل الإدراج المكرر للسياسة.
- [x] **16** `0015_audit_chain_verify.sql`: `order by r.seq` ⇒ **`order by seq`**.
- [x] **17** **مهاجرة جديدة `0016_audit_payload_grant.sql`**: منح EXECUTE على `private.audit_chain_payload` لـ`authenticated/service_role`.
- [x] **18** `0003_aal1_rejected.sql`: التقاط `admin_user` **قبل** تبديل الدور.
- [x] **19** `0010_chain_integrity.sql`: التوكيدان تحت جلسة aal2 المخوّلة قبل `as_superuser`.
- [x] **20** دمج الـworkflowين وحذف `db-pgtap.yml`.
- [x] **21** `concurrency: cancel-in-progress: true`.
- [x] **22** `deno check` مبكراً قبل Docker.

---

## دفتر الأعداد — بالمقيس

| البند | القيمة | المصدر |
|---|---|---|
| مهاجرات | **16** (0001–0016) | تقرير المالك |
| ملفات pgTAP | **15** | `Files=15` |
| توكيدات pgTAP | **53** | `Tests=53` · `Result: PASS` |
| جداول الطبقة 0 | **13** | مُختبَر (`0001_rls_enabled`) |
| جداول تطبيق | **0** | مُختبَر |
| وحدات vendor | **10 + manifest** | حارس checksum |
| أدوار/صلاحيات/ربط/SoD مزروعة | **12 / 152 / 528 / 5** | `generate-seed.mjs` |
| دوال Edge typechecked | **3** | `deno check` |
| **أساس متشابك** | Mobile **345/1980** · contracts **43/329** · Admin **6/25** | لم تُمسّ |

### توزيع توكيدات pgTAP (15 ملفاً · 53)

| الملف | توكيدات | يقيس |
|---|---|---|
| `0000_pgtap_setup` | 1 | الامتداد والحاضنة والمنح |
| `0001_rls_enabled` | 2 | صفر جدول بلا RLS · **13 جدولاً** |
| `0002_grants_matrix` | 4 | anon صفر · لا تعديل تدقيق · `staff_profiles` SELECT فقط |
| `0003_aal1_rejected` | 3 | aal1 لا يرى شيئاً · aal2 يرى |
| `0004_enums_match_contracts` | 5 | مقارنة حرفية بمصفوفات contracts |
| `0005_per_role_visibility` | 12 | RLS يوافق الكتالوج لكل دور |
| `0006_sod_enforced` | 4 | شخصان · حصرية Auditor · لا تجاوز |
| `0007_no_self_grant` | 2 | منع منح النفس |
| `0008_assignments_readable` | 2 | **لا `42P17`** |
| `0009_audit_immutable` | 3 | UPDATE/DELETE/TRUNCATE مرفوضة |
| `0010_chain_integrity` | 4 | تكوين 64 صفراً · سلسلة سليمة |
| `0011_chain_no_fork` | 2 | لا تفرّع |
| `0012_seed_guard` | 3 | مدخلات قرار الحارس |
| `0013_allowed_write_returns` | 2 | كتابة مسموحة بـ`RETURNING` |
| `0014_invitation_ttl_policy` | 4 | **7 أيام + قابلة للتغيير** |
| **المقيس** | **53** | `Result: PASS` |

---

## الدروس المُلزِمة

### القاعدة والسياسات
- [ ] **السياسات لا تُلغي المنح** ⇒ `revoke` ثم منح صريح، **واختبار منح** بجانب اختبار RLS.
- [ ] **Permissive تُدمَج بـ`OR`** ⇒ شرط aal2 **RESTRICTIVE** دائماً.
- [ ] **`FORCE RLS` على جدول تقرأه سياسة عبر DEFINER يُنتج `42P17`**.
- [ ] **دوال الصلاحية في سكيما غير مكشوفة** + `search_path = ''` + أسماء مؤهّلة.
- [ ] **أي VIEW بـ`security_invoker = true`**.
- [ ] **سلسلة هاش بلا `UNIQUE(prev_hash)` وقفل استشاري تُنتج تفرّعاً**.
- [ ] **منح دالة جديدة بمهاجرة جديدة** — لا تعديل لمهاجرة منفَّذة.
- [ ] **`order by r.seq` داخل حلقة `FOR r IN SELECT *` غامض** ⇒ `order by seq`.

### pgTAP
- [ ] **`FOREACH … IN ARRAY` يحتاج متغيّر مصفوفة** لا `SELECT` مباشراً.
- [ ] **نتائج TAP تُهدر داخل `DO`** ⇒ جدول مؤقت + **توكيدات عليا**.
- [ ] **المنع بـ`using` ⇒ `is_empty` + بقاء الصف** · **المنع بمنح/check ⇒ `throws_ok('42501')`**.
- [ ] **لا `lives_ok` لكتابة مسموحة** — ينجح على صفر صفوف ⇒ **`returning`**.
- [ ] **التقاط المعرّف قبل تبديل الدور** · **التوكيد تحت الجلسة المخوّلة قبل `as_superuser`**.
- [ ] **CI يبذر قبل pgTAP** ⇒ اختبار الحارس يفحص **مدخلات القرار** لا غياب الصف.
- [ ] **الحاضنة تحتاج منح USAGE/EXECUTE** على سكيما `tests`.

### البيئة والعمليات
- [ ] **CLI 3.6.0 يولّد `config.jsonc` لا `config.toml`** — اقرأ المولَّد الحقيقي.
- [ ] **`[auth.mfa.totp]` افتراضه `false`** ⇒ بلا تفعيل صريح كل سياسة ترفض كل شيء.
- [ ] **الاختبار السلبي يحتاج `grep` على سبب الرفض** وإلا نجح على أي فشل.
- [ ] **مخرجات `supabase start` تحوي مفاتيح محلية** ⇒ حجب عند النجاح وفلترة عند الفشل.
- [ ] **لا تعطيل ضابط سلسلة توريد (npm `allow-git` / Deno dependency age) لتحصيل الأخضر**.
- [ ] **`EALLOWGIT` حاجز بيئة** ⇒ vendor مصغّر + checksum.
- [ ] **وسمان على التزام واحد طبيعية** ⇒ `git tag --points-at`.
- [ ] **دفتر الأعداد من المقيس** · **لا أرقام مخترعة** · **لا ادعاء نجاح غير مُشغَّل**.
- [ ] **workflow واحد + `cancel-in-progress`** · الفحص الرخيص قبل الثقيل.

---

## البنود المفتوحة (في PROJECT_CONTEXT §8)

- [ ] **B12** الدوال لم تُستدعَ HTTPياً ⇒ AD25/AD26.
- [ ] **B13** لا ذرّية Auth↔DB — تعويض `deleteUser` معلن.
- [ ] **B14** COI ذو العلاقة بلا مصدر علاقات ⇒ AD25.
- [ ] **B4** قرارات بشرية معلّقة (مدة JIT · خمول · احتفاظ · نصاب · مصفوفة أدوار · تصدير).
- [ ] **B3** لا مشروع سحابي ⇒ AD26/AD31 · **B11** الطبقتان 1 و2 ⇒ P18 وAD25.
- [ ] **B9/B10/B15** ازدواج vendor · غياب FORCE · عمر تبعية Deno — **مقبولة معلَنة**.

---

## بوابات التشابك

| البوابة | الشرط | الحالة |
|---|---|---|
| G1 · G2 · G5 | azib-mobile (M2 · P17 Lite · M2b) | **مغلقة** |
| G3 | Admin AD01+AD02 | **مغلقة** |
| G4 | AD03 + وسم `v0.1.0` | **مغلقة** (`72ba151…`) |
| **G6** | **AD09.1+2+3 بأدلة CI** | **مُحقَّقة بالأدلة** — الوسم `gate-G6` بعد الدمج |
