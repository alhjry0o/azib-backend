# DECISIONS — سجل القرارات المعماريّة (azib-backend)

> لا يُغيَّر قرار **Accepted** إلا بـADR جديد يشير إليه ويشرح السبب، وبموافقة المالك.
> **مستودع عام:** لا أسرار ولا بيانات حقيقية.
> **العدد الحالي: 13 قراراً (ADR-0001 … ADR-0013).**

## قالب ADR
- **التاريخ** · **الحالة** · **السياق** · **القرار** · **البدائل** · **التبعات** · **معايير المراجعة** · **المراجع**

---

## ADR-0001 — azib-backend يملك القاعدة والفرض فقط

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted
- **السياق:** أربعة مستودعات تتشارك نطاقاً واحداً. وضع Schema أو RLS في مستودع واجهة يجعل الفرض تابعاً لجمهور، ويكرّر التعريفات.
- **القرار:** هذا المستودع يملك **Schema · المهاجرات · RLS · Edge · التحقق النهائي · سجل التدقيق**. **لا واجهة ولا منطق عرض ولا تعريف محلي للحالات.** admin وmobile يستهلكان `azib-contracts`؛ **backend يفرض**. لا يستورد أي مستودع من `azib-admin`.
- **البدائل:** Schema داخل كل عميل (فرض متباعد)؛ مستودع واحد للجميع (خلط جمهورين وسطح صلاحيات أوسع).
- **التبعات:** + مكان واحد للفرض قابل للاختبار على مستوى القاعدة. − تنسيق إصدارات بين المستودعات.
- **معايير المراجعة:** تغيّر جوهري في حدود الجمهور.
- **المراجع:** `AGENT_RULES §0.1` · `azib-admin` ADR-0001.

---

## ADR-0002 — AD09 يبني الطبقة 0 فقط (13 جدولاً)

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted
- **السياق:** بناء جداول التطبيق قبل استقرار الموظفين/الأدوار/التدقيق يعني سياسات بلا أساس، وتكرار جداول الموبايل في مستودعين.
- **القرار:** **13 جدولاً حصراً:** `staff_profiles` · `roles` · `permissions` · `role_permissions` · `staff_role_assignments` · `access_grants` · `sod_rules` · `staff_invitations` · `login_events` · `audit_logs` · `audit_anchors` · `system_settings` · `policy_versions`. **الطبقة 1 يبنيها Mobile P18، والطبقة 2 AD25.** **صفر جدول تطبيق في AD09** — مُختبَر في `0001_rls_enabled`.
- **البدائل:** بناء كل الطبقات الآن (سياسات بلا أساس + تكرار)؛ تأجيل الطبقة 0 إلى AD25 (يترك Edge بلا فرض).
- **التبعات:** + أساس أمني مُختبَر قبل أي ميزة (**16 مهاجرة · 15/53 pgTAP**). − AD25/P18 حاجزان لأي شاشة تطبيق.
- **معايير المراجعة:** AD25 · Mobile P18.
- **المراجع:** `docs/DATABASE_SCHEMA.md` · `AGENT_RULES §0.2/§0.5`.

---

## ADR-0003 — العقود تُستهلك كـvendor مصغّر (10 وحدات) ومولّد من clone شقيق

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted · **مُؤكَّد بالتشغيل في AD09.3**
- **السياق:** **npm 12.2.3 يمنع اعتمادات Git (`EALLOWGIT` · `allow-git=none`)** — ضابط سلسلة توريد لا عيب كود. وEdge (Deno) يحتاج الكتالوج وقت التشغيل، والمولّد يحتاجه وقت التوليد. ونسخ الحزمة كاملة يجرّ وحدات لا حاجة لها.
- **القرار:**
  - **المولّد** `scripts/generate-seed.mjs` يقرأ **`dist` من clone شقيق عند `v0.1.0`** ويُخرج **SQL ملتزَماً** ⇒ لا تبعية وقت تشغيل للمولّد.
  - **`contracts-vendor/` = 10 وحدات بالضبط:** `permissions/{catalog,roles,index}` · `sod/{rules,evaluate,index}` · `dto/reason-required` · `schemas/common` · `schemas/admin/{audit-event,settings-policy}`.
  - **البراميل `enums/index` · `dto/index` · `schemas/admin/index` لا تُنسخ** (تجرّ 8+1+14 وحدة).
  - **المجموعة مغلقة تحت الاستيراد** · **متتبَّعة في Git · مولَّدة · لا تحرير يدوي · checksum يفشل على أي تعديل**.
  - **`deno.json` بخريطة `"zod": "npm:zod@4.6.7"`** لأن ملفات الـvendor تستورد `zod` عارياً.
  - **التحقّق من الوسم بـ`git tag --points-at HEAD`** لا `describe --exact-match` (وسمان على التزام واحد طبيعية).
- **البدائل:** `allow-git=all` (**مرفوض نصّاً**)؛ نسخ الحزمة كاملة؛ نسخ يدوي بلا checksum؛ إعادة كتابة الكتالوج هنا.
- **التبعات:** + صفر تعطيل لضابط · **10 وحدات + manifest سليمة في CI**. − ازدواج معلن (B9) · ضجيج مراجعة مولَّد.
- **معايير المراجعة:** ترقية وسم العقود · أي وحدة جديدة تلزم الـEdge.
- **المراجع:** `scripts/{sync-contracts,check-contracts-vendor,generate-seed}.mjs` · `contracts-vendor/manifest.json` · `azib-mobile` ADR-0127.

---

## ADR-0004 — aal2 RESTRICTIVE، ودوال الصلاحية في سكيما private، وعميلان في invite-staff

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted · **مُفصَّل في AD09.1/AD09.3**
- **السياق:** سياسة Permissive تُدمَج بـ`OR` ⇒ **لا تفرض** aal2. ودالة صلاحية مكشوفة قابلة للنداء العام واختطاف `search_path`. وEdge يحتاج التحقق من صلاحية المستدعي بلا كشف السكيما الخاصة. وتمرير JWT المستخدم مع المفتاح الخدمي يُجري Admin API تحت RLS المستخدم فيفشل الإنشاء.
- **القرار:**
  - **`(select auth.jwt()->>'aal') = 'aal2'`** في سياسة **`AS RESTRICTIVE`** على **كل جدول من الـ13** لدور `authenticated`.
  - **`private.has_permission` / `private.has_role`**: `SECURITY DEFINER` · **`SET search_path = ''`** · أسماء مؤهّلة · `revoke execute from public` · منح صريح.
  - **سكيما `private` غير مكشوفة** في `[api]` ولا `pgrst.db_schemas`.
  - **أي VIEW `security_invoker = true`**؛ ومناظير `public.my_role_assignments` / `public.my_permissions` هي وسيلة تفويض Edge.
  - **`invite-staff` عميلان منفصلان:** عميل بـJWT المستخدم للتحقق عبر `my_permissions`، ثم **عميل خدمي بلا تمرير JWT المستخدم** لـ`generateLink`.
  - **`generateLink({ type:'invite', email, options? })`** يُنشئ المستخدم · لا يرسل بريداً · يُعيد `properties.hashed_token` ⇒ **يُخزَّن في `token_hash` كما هو بلا إعادة تجزئة**. **`action_link`/`email_otp` تُعاد مرة ولا تُسجَّل ولا تُخزَّن**. **لا `redirectTo` في AD09**.
  - **`inviteUserByEmail` مرفوض** — يرسل بريداً ولا يُعيد رمزاً.
  - **TOTP فقط**؛ Phone MFA مدفوع ⇒ مستبعد.
- **البدائل:** Permissive لـaal2؛ دوال في `public`؛ كشف `private`؛ تمرير JWT مع المفتاح الخدمي؛ `inviteUserByEmail` + اختراع `token_hash`.
- **التبعات:** + فرض حقيقي مُختبَر · سطح نداء أدنى. − **لا ذرّية Auth↔DB** (B13) ⇒ تعويض `admin.deleteUser`. − **الدوال typechecked فقط** (B12).
- **معايير المراجعة:** AD25/AD26 (runtime) · أي سياسة أو منظور جديد.
- **المراجع:** `0007_private_functions.sql` · `0008_rls_enable.sql` · `0013_views.sql` · `functions/invite-staff/index.ts` · `functions/_shared/{clients,authorize}.ts`.

---

## ADR-0005 — revoke ثم منح صريح، واختبار منح بجانب اختبار RLS

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted · **مُصحَّح في AD09.1**
- **السياق:** **السياسات لا تُلغي المنح.** منح افتراضي عام على `public` يبقى سارياً مع RLS، فيصبح `anon` قادراً على عمليات لا تقصدها أي سياسة.
- **القرار:** `revoke all on all tables in schema public from anon, authenticated` ثم **منح صريح لكل جدول**؛ **`anon` بلا أي منح**؛ **`staff_profiles` SELECT فقط — بلا UPDATE ولا سياسة كتابة**؛ **`audit_logs`/`audit_anchors` إلحاق فقط**؛ `service_role` للخادم مع **REVOKE UPDATE/DELETE/TRUNCATE** حتى عنه. **اختبار pgTAP يفحص المنح** (`0002_grants_matrix`) بجانب «لا جدول بلا RLS».
- **البدائل:** الاعتماد على RLS وحدها (وهم أمان)؛ منح عام ثم تضييق بالسياسات.
- **التبعات:** + ضابطان مستقلان مُختبَران. − كل جدول جديد يحتاج منحاً صريحاً وإلا فشل الوصول (مقصود).
- **معايير المراجعة:** أي جدول جديد.
- **المراجع:** `0010_grants.sql` · `supabase/tests/0002_grants_matrix.sql`.

---

## ADR-0006 — لا FORCE RLS على staff_role_assignments

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted
- **السياق:** سياسة الجدول تستدعي `private.has_permission` التي تقرأ الجدول نفسه. مع `FORCE ROW LEVEL SECURITY` يخضع **مالك الجدول** (وهو مالك دالة DEFINER) للسياسة ⇒ **دورة لا نهائية `42P17`**.
- **القرار:** **`ENABLE` بلا `FORCE`** على `staff_role_assignments`. دالة DEFINER يملكها مالك الجدول تقرأه متجاوزةً RLS ⇒ لا دورة. وسياسة «صفوفي» **لا تنادي الدالة** إطلاقاً. **اختبار `0008_assignments_readable` يثبت أن القراءة كدور staff تكتمل**.
- **البدائل:** FORCE + `BYPASSRLS` (صلاحية زائدة)؛ FORCE + سياسة لا تقرأ الجدول (تفقد فحص النطاق)؛ تخزين الصلاحية في claim (قابل للتزوير).
- **التبعات:** + لا دورة، والفحص يبقى في القاعدة. − **مالك الجدول يتجاوز RLS** ⇒ يُعلن (B10) ويُحصر في دوال DEFINER محدودة.
- **معايير المراجعة:** أي سياسة جديدة تقرأ الجدول.
- **المراجع:** `0008_rls_enable.sql` · `0009_policies.sql` · `supabase/tests/0008_assignments_readable.sql`.

---

## ADR-0007 — سلسلة هاش التدقيق بقفل استشاري وقيد فريد وحمولة واحدة مشتركة

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted · **مُوسَّع في AD09.3 (0015/0016)**
- **السياق:** سجل إلحاق فقط بلا سلسلة يقبل تعديلاً صامتاً. وسلسلة بلا قيد ولا قفل تُنتج **تفرّعاً** تحت التزامن. وإعادة إنتاج تنسيق `jsonb::text` في JS هشّة وتكرّر المنطق.
- **القرار:**
  - `audit_logs`: `seq` هوية تصاعدية · **`prev_hash text not null UNIQUE`** · `row_hash text not null UNIQUE` · **التكوين 64 صفراً**.
  - **BEFORE INSERT**: `pg_advisory_xact_lock` ⇒ تسلسل · آخر `row_hash` بترتيب `seq` · `row_hash = sha256(prev_hash || canonical)` عبر `extensions.digest`.
  - **`private.audit_chain_payload(audit_logs)` (0015) هي الموضع الوحيد للتطبيع** — يستدعيها **الكاتب والمتحقق معاً** ⇒ صفر تكرار. **التحقق في SQL لا JS.**
  - **`public.verify_audit_chain()` (0015)**: `security invoker` + فحص `audit.integrity.verify` داخلياً ⇒ كشفه عبر PostgREST لا يسرّب شيئاً. يعيد `{ ok, length, headHash, brokenAtSeq }`.
  - **`REVOKE UPDATE, DELETE, TRUNCATE`** + **trigger BEFORE UPDATE/DELETE/TRUNCATE يرفع استثناءً** · **`audit_anchors` إلحاق فقط** بـ`UNIQUE(seq)`.
  - **منح EXECUTE على دالة الحمولة بمهاجرة جديدة `0016`** (ADR-0013).
- **البدائل:** سلسلة بلا قيد؛ قفل جدولي؛ هاش بلا `prev`؛ إعادة إنتاج التنسيق في JS؛ الاعتماد على المنح وحدها.
- **التبعات:** + عبث مكشوف بإعادة الحساب · كتابة متسلسلة مُختبَرة (`0010`/`0011`). + **لا تجاوز حتى لمالك القاعدة:** `verify_audit_chain()` رفضت جلسة `postgres` بلا JWT بـ`AUDIT_VERIFY_FORBIDDEN` — الفحص داخل الدالة لا في المنح. − الإنتاجية مقيدة بالتسلسل (مقبول لسجل تدقيق).
- **معايير المراجعة:** أي عمود جديد يدخل الحمولة · سياسة الاحتفاظ.
- **المراجع:** `0011_audit_chain.sql` · `0015_audit_chain_verify.sql` · `0016_audit_payload_grant.sql` · `functions/verify-audit-chain/index.ts`.

---

## ADR-0008 — حارس بذر fail-closed، وconfig.jsonc، ولا مشروع سحابي في AD09

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted · **مُصحَّح في AD09.2**
- **السياق:** تشغيل بذرة في إنتاج يلوّث التدقيق والإعدادات. ولا مشروع سحابي ولا أسرار في AD09. و**CLI 3.6.0 يولّد `config.jsonc` لا `config.toml`** — الكتابة من الذاكرة كانت ستُنتج تهيئة غير صالحة.
- **القرار:**
  - **الحارس داخل SQL**: يقرأ صف `system_settings` بمفتاح `environment`؛ **مفقود أو `NULL` ⇒ `RAISE EXCEPTION`**. يسمح فقط عند `is_production=false` **و**`allow_seed=true`. **idempotent**.
  - **الصف لا تُنشئه أي مهاجرة**؛ **`supabase/ci/environment.sql`** bootstrap محلي/CI منفصل — **ليس مهاجرة**.
  - **التهيئة من `supabase init` الحقيقي (`config.jsonc`)** مع: `project_id=azib-backend` · **`api.auto_expose_new_tables=false`** · **`[auth.mfa.totp] enroll_enabled/verify_enabled=true`** (افتراضهما `false` ⇒ بلا تفعيلهما **aal2 غير قابل للوصول**) · **`db.seed.enabled=false`** · `sql_paths=["./seed.sql"]` · **`private` غير مكشوفة**.
  - **البذر صريح في CI**: `db reset --sql-paths ci/environment.sql --sql-paths seed.sql` · **واختبار سلبي** بـ`--sql-paths seed.sql` وحده **مع `grep "seed refused"`**.
  - **لا مشروع سحابي في AD09**؛ stack محلي في CI؛ الدليل توثيق فقط؛ الإنشاء في **AD26/AD31**.
  - **`gen types typescript --local`** ⇒ **artifact** · **CLI مثبّت 3.6.0** لا `latest`.
  - **مخرجات `supabase start` محجوبة عند النجاح ومُفلترة عند الفشل** (تطبع مفاتيح محلية).
- **البدائل:** حارس في السكربت؛ افتراضي مسموح؛ `config.toml` من الذاكرة؛ إنشاء مشروع الآن؛ `latest`؛ طباعة مخرجات `start`.
- **التبعات:** + لا بذرة إنتاجية سهواً · تهيئة صالحة · لا مفاتيح في السجلات. − CI يخطو خطوة صريحة لإدراج صف البيئة.
- **معايير المراجعة:** AD26/AD31 · ترقية CLI · أي تغيير في مفاتيح البيئة.
- **المراجع:** `supabase/config.jsonc` · `supabase/seed.sql` · `supabase/ci/environment.sql` · `.github/workflows/db-tests.yml` · `docs/SUPABASE_PROJECT_SETUP.md`.

---

## ADR-0009 — قياس pgTAP صحيح، وpgtap خارج مهاجرات الإنتاج

- **التاريخ:** 2026-12-09 · **الحالة:** Accepted
- **السياق:** `lives_ok` ينجح على **صفر صفوف** ⇒ يُثبت «نجاحاً» بلا كتابة. والمنع بـ`using` يُخفي الصفوف ولا يرمي ⇒ `throws_ok` يفشل ظلماً. وامتداد اختبار في مهاجرة إنتاجية سطح زائد.
- **القرار:**
  - **المنع بـ`using` ⇒ `is_empty` + قراءة تُثبت بقاء الصف.**
  - **المنع بمنح أو `with check` ⇒ `throws_ok` بكود `42501`.**
  - **الكتابة المسموحة تُثبَت بـ`returning`** لا `lives_ok`.
  - **تبديل الهوية بـ`set local role` + `request.jwt.claim.*`** (ومعه `request.jwt.claims` لأن `auth.jwt()` يقرأ الـJSON كاملاً).
  - **`create extension pgtap with schema extensions` يُنفّذه مُشغّل الاختبارات فقط** — لا مهاجرة إنتاج.
  - ملفات `.sql` تحت `supabase/tests/` وتُشغَّل بـ`supabase test db`.
- **البدائل:** `lives_ok` للكتابة؛ `throws_ok` للمنع بـusing؛ pgtap في مهاجرة.
- **التبعات:** + اختبارات تقيس ما تدّعيه (**15/53 PASS**). − كل اختبار يحتاج تصريحاً بالآلية المتوقعة.
- **معايير المراجعة:** أي جدول/سياسة جديدة.
- **المراجع:** `supabase/tests/**` · ADR-0012 (الحاضنة والترتيب).

---

## ADR-0010 — مدة الدعوة 7 أيام كسياسة خادم قابلة للتغيير

- **التاريخ:** 2026-12-17 · **الحالة:** Accepted · **قرار مالك صريح**
- **السياق:** ترك `expires_at` للعميل يجعل مدة الدعوة قابلة للتجاوز من الشاشة، وتثبيت رقم في الكود يخالف نمط «القيم من الإعدادات». والمالك حسم **7 أيام** وطلب أن تبقى **قابلة للتغيير مستقبلاً**.
- **القرار:**
  - **`policy_versions`**: صف `key='staff_invitation'` · `version=1` · `status='published'` · `value={"ttlDays":7}`.
  - **`system_settings`**: صف `key='staff_invitation'` بنفس القيمة + `active_policy_version_id` يشير إلى النسخة.
  - **`private.staff_invitation_ttl_days()`**: يقرأ القيمة، **يرفض الغياب/غير الرقمي/غير الموجب** ⇒ **fail-closed بلا افتراضي مخترع**.
  - **trigger `staff_invitations_set_expiry` BEFORE INSERT**: يضبط `expires_at = created_at + make_interval(days => ttl)` ⇒ **يتجاوز أي قيمة عميل**.
  - **التغيير مستقبلاً** = نشر `policy_versions` جديدة وتحديث `system_settings` — **بلا نشر كود**.
  - **اختبار `0014_invitation_ttl_policy`** يثبت **7 أيام** ثم **14 يوماً بعد تغيير السياسة**.
- **البدائل:** رقم مثبّت في الكود؛ `expires_at` من العميل؛ افتراضي عند غياب السياسة (يخفي نقص التهيئة).
- **التبعات:** + مدة محسومة وقابلة للضبط · قيمة العميل لا تُلتفت. − **بقية المدد ما زالت معلّقة** (JIT · خمول · احتفاظ) — **هذه وحدها محسومة**.
- **معايير المراجعة:** قرار المالك بتغيير المدة (نسخة سياسة جديدة).
- **المراجع:** `0014_invitation_ttl_policy.sql` · `supabase/tests/0014_invitation_ttl_policy.sql`.

---

## ADR-0011 — workflow واحد، وترتيب الفحوص، واحترام عمر تبعية Deno

- **التاريخ:** 2026-12-17 · **الحالة:** Accepted
- **السياق:** وُجد ملفّان (`db-tests.yml` و`db-pgtap.yml`) يشغّل كل منهما `supabase start` ⇒ ضعف زمن CI وتضاعف احتمال تعارض المنافذ. وBuilds متجاوَزة تُهدر دقائق. و`deno check` كان يفشل بعد Docker ⇒ تشخيص متأخر لفشل رخيص. و**نافذة عمر تبعية Deno** منعت فحصاً مؤقتاً.
- **القرار:**
  - **workflow واحد `.github/workflows/db-tests.yml`** · **حُذف `db-pgtap.yml`**.
  - **`concurrency: cancel-in-progress: true`** لإلغاء Builds المتجاوَزة.
  - **`deno check` مبكراً قبل Docker** — الفحص الرخيص قبل الثقيل.
  - **`permissions: contents: read`** · **لا `continue-on-error` على أي بوابة**.
  - **نافذة عمر التبعية تُحترم بالانتظار** — **لم يُعطّل ضابط Deno** ولم تُضف استثناءات.
  - **حجب مخرجات `supabase start`** عند النجاح وفلترتها عند الفشل.
- **البدائل:** ملفّان مستقلان؛ `continue-on-error` لتجاوز فشل عابر؛ تعطيل ضابط عمر التبعية؛ نقل `deno check` بعد Docker.
- **التبعات:** + CI أقصر وتشخيص أسرع · لا مفاتيح في السجلات. − **إلغاء build جارٍ** قد يُخفي نتيجة وسيطة (مقبول: النتيجة الأخيرة هي الحكم).
- **معايير المراجعة:** أي فحص جديد ثقيل · ترقية Deno/CLI.
- **المراجع:** `.github/workflows/db-tests.yml`.

---

## ADR-0012 — حاضنة pgTAP في سكيما tests، وتوكيدات عليا، وترتيب البذر

- **التاريخ:** 2026-12-17 · **الحالة:** Accepted
- **السياق:** ثلاثة أعطال قياسية ظهرت فعلاً: (1) Helpers في سكيما `tests` بلا منح ⇒ فشل كل اختبار يستدعيها؛ (2) **`EXECUTE` داخل `DO` يُهدر نتائج TAP** ⇒ توكيدات لا تُعدّ؛ (3) CI يبذر البيئة **قبل** pgTAP ⇒ اختبار «الصف غائب» يفشل ظلماً.
- **القرار:**
  - **`0000_pgtap_setup.sql`** يُنشئ الامتداد وسكيما `tests` والـhelpers **خارج معاملة الاختبار** (لتبقى)، **ويمنح USAGE/EXECUTE** عليها.
  - **`0005_per_role_visibility.sql`**: جدول مؤقت يجمع النتائج داخل الحلقة، ثم **توكيدات TAP عليا** خارجه ⇒ **12 توكيداً تُعدّ فعلاً**.
  - **`0012_seed_guard.sql`** يفحص **مدخلات قرار الحارس** (غياب/`NULL`/إنتاج) لا غياب الصف بعد البذر.
  - **`0003_aal1_rejected.sql`** يلتقط `admin_user` **قبل** تبديل الدور · **`0010_chain_integrity.sql`** يوكّد تحت جلسة aal2 المخوّلة **قبل** `as_superuser`.
  - **`FOREACH … IN ARRAY` بمتغيّر مصفوفة** لا `SELECT` مباشر.
- **البدائل:** helpers داخل معاملة كل اختبار (تُلفّ)؛ توكيدات داخل `DO` (تُهدر)؛ اختبار الحارس على غياب صف يُنشئه CI (فشل كاذب).
- **التبعات:** + **53 توكيداً تُعدّ وتُبلَّغ** · لا فشل كاذب. − الحاضنة تبقى في القاعدة المحلية (مقبول: stack اختبار).
- **معايير المراجعة:** أي helper جديد · أي تغيير في ترتيب CI.
- **المراجع:** `supabase/tests/{0000,0003,0005,0010,0012}_*.sql` · `.github/workflows/db-tests.yml`.

---

## ADR-0013 — منح الدوال الجديدة بمهاجرة جديدة لا بتعديل منفَّذة

- **التاريخ:** 2026-12-17 · **الحالة:** Accepted
- **السياق:** `0015` أنشأت `private.audit_chain_payload` ومنحت EXECUTE للدوال الأخرى فقط ⇒ `public.verify_audit_chain()` (security invoker) فشل عند استدعاء الحمولة بدور `authenticated`. و«إصلاح» `0015` كان سيخالف قاعدة عدم تعديل مهاجرة منفَّذة ويُنتج انحرافاً بين البيئات.
- **القرار:**
  - **مهاجرة جديدة `0016_audit_payload_grant.sql`** تمنح **EXECUTE على `private.audit_chain_payload`** لـ`authenticated` و`service_role`.
  - **`0015` لم تُمسّ** — قاعدة عامة: **أي منح/تصحيح لاحق على كائن أنشأته مهاجرة منفَّذة يُسلَّم بمهاجرة جديدة**.
  - القاعدة تسري على المنح والدوال والسياسات على السواء.
- **البدائل:** تعديل `0015` (انحراف بيئات)؛ جعل الدالة `security definer` (صلاحية زائدة)؛ كشف سكيما `private` (سطح نداء).
- **التبعات:** + تاريخ مهاجرات قابل للتتبع · صفر انحراف. − عدد المهاجرات ينمو (16) — مقبول ومقصود.
- **معايير المراجعة:** لا — قاعدة عملية دائمة.
- **المراجع:** `0016_audit_payload_grant.sql` · `AGENT_RULES §1.2`.
