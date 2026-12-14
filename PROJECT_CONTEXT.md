# PROJECT_CONTEXT — السياق الدائم لمستودع azib-backend

> يُقرأ في بداية كل مرحلة ويُحدَّث في نهايتها قبل إعلانها Done.
> **مستودع عام:** لا أسرار ولا بيانات شخصية حقيقية.

آخر تحديث: **AD09.1 — Governance + Schema Design + Setup Guide (وثائق فقط).**
**حالة التحقق:** لا بناء ولا اختبارات في هذا الجزء — **لم يُشغَّل شيء**.
**المستودع:** كان فارغاً تماماً؛ AD09.1 أضاف **7 ملفات وثائق** فقط.
**الأساس المتشابك:** Mobile **345/1980** · contracts **43/329** (`v0.1.0`) · Admin **6/25** · **G1–G5 مغلقة**.

---

## 1) القرارات التقنية

| القرار | القيمة المعتمدة | الحالة | المرجع |
|---|---|---|---|
| ملكية الطبقة | Schema/RLS/Edge/التدقيق هنا فقط | مُعتمد | ADR-0001 |
| **نطاق AD09** | **الطبقة 0 فقط — 13 جدولاً · صفر جدول تطبيق** | مُعتمد | ADR-0002 |
| استهلاك العقود | **vendor مصغّر 10 وحدات + مولّد يقرأ clone شقيقاً** · لا اعتماد Git | مُعتمد | ADR-0003 |
| **aal2** | سياسة **`AS RESTRICTIVE`** · `(select auth.jwt()->>'aal') = 'aal2'` | مُعتمد | ADR-0004 |
| دوال الصلاحية | سكيما **`private` غير مكشوفة** · DEFINER · `search_path = ''` | مُعتمد | ADR-0004 |
| المنح | `revoke all … from anon, authenticated` ثم منح صريح + **اختبار منح** | مُعتمد | ADR-0005 |
| **FORCE RLS** | **ممنوع على `staff_role_assignments`** (دورة `42P17`) | مُعتمد | ADR-0006 |
| سلسلة التدقيق | `UNIQUE(prev_hash)` + قفل استشاري + 64 صفراً + REVOKE + trigger | مُعتمد | ADR-0007 |
| حارس البذر | داخل SQL · **fail-closed** · idempotent · صف `environment` لا تُنشئه مهاجرة | مُعتمد | ADR-0008 |
| مشروع سحابي | **لا مشروع في AD09** · التحقق على stack محلي في CI | مُعتمد | ADR-0008 |
| pgTAP | `is_empty` للمنع بـusing · `throws_ok('42501')` للمنح/check · **`returning` لا `lives_ok`** | مُعتمد | ADR-0009 |
| المناظير | أي VIEW لاحقاً **`security_invoker = true`** | مُعتمد | ADR-0004 |
| Edge والهوية | `invite-staff` بالمفتاح الخدمي **بلا تمرير JWT المستخدم** | مُعتمد | ADR-0004 |
| pgtap | يُنشئه مُشغّل الاختبارات — **لا مهاجرة إنتاج** | مُعتمد | ADR-0009 |
| MFA | **TOTP فقط** (مجاني) · Phone MFA مدفوع ⇒ غير مستخدم | مُعتمد | HRD §1 #11 |

### 1.1 الحقائق المتحققة من التوثيق الرسمي (بتحقق المالك)

| الحقيقة | القيمة |
|---|---|
| `aal` | **`aal1` / `aal2` فقط** · claim مطلوب · القراءة `(select auth.jwt()->>'aal')` |
| نوع السياسة | **`AS RESTRICTIVE` إلزامي** — Permissive تُدمَج بـ`OR` ولا تفرض aal2 |
| TOTP | مجاني ومُمكَّن على كل المشاريع افتراضياً |
| واجهات MFA | `mfa.enroll` · `mfa.challenge` · `mfa.verify` · `mfa.getAuthenticatorAssuranceLevel` |
| **`config.toml`** | **`[auth.mfa.totp] enroll_enabled` و`verify_enabled` افتراضهما `false`** ⇒ تفعيلهما صراحةً إلزامي وإلا **aal2 غير قابل للوصول** |
| `[auth.mfa]` | `max_enrolled_factors` افتراضه **10** |
| pgTAP | `supabase test db` · حد أدنى CLI **v1.11.4** · ملفات `.sql` تحت `supabase/tests/` · `create extension pgtap with schema extensions` |
| Deno | التبعيات بـ`npm:` أو `jsr:` ⇒ **`npm:zod@4.6.7`** |

### 1.2 Enums — مولّدة لا مكتوبة

**من contracts (يقارنها اختبار pgTAP حرفياً):** `admin_role` (12 من `ADMIN_ROLES`) · `module_key` (17 من `MODULE_KEYS`) · `sod_action` (4 من `SOD_ACTIONS`) · `sod_rule_kind` (5 مشتقة من `SOD_RULES[].kind`) · `data_origin` (2 من `DataOriginSchema.options`).

**محلية معلَنة (لا مقابل لها في contracts · بنيوية لا سياسة):** `staff_status` · `invitation_status` · `access_grant_status` · `policy_version_status` · `login_event_outcome`. **قيمها في `docs/DATABASE_SCHEMA.md §3`.**

---

## 2) إصدارات الأدوات

> **المصدر: `ad09-scan.txt` (تشغيل فعلي) + `package.json` المرفق للعقود.** لا رقم من الذاكرة.

| الأداة | الإصدار | مصدر التحقق |
|---|---|---|
| Node.js | **v26.14.0** | `ad09-scan.txt §A` |
| npm | **12.2.3** | `ad09-scan.txt §A` |
| Docker | موجود (`/usr/bin/docker`) | `ad09-scan.txt §A` |
| **Supabase CLI** | **3.6.0** — **يُثبَّت دقيقاً في CI، لا `latest`** | `ad09-scan.txt §B` |
| zod (Edge عبر `npm:`) | **4.6.7** | `ad09-scan.txt §C` |
| azib-contracts | **v0.1.0** · SHA `72ba151e8c96fe8d87c5b757af6ebe2870ef2e54` | `ad09-scan.txt §C` |
| Postgres / GoTrue / PostgREST / Deno runtime | **غير مثبّتة يدوياً** — يحدّدها CLI 3.6.0 عبر صور الـstack | **لا أرقام مخترعة**؛ تُقرأ من `supabase start` في AD09.2 |
| pgTAP | يُثبّته الـstack كامتداد | الإصدار يُقرأ من `select extversion` في AD09.2 |

**لا `package.json` في هذا المستودع بعد.** المولّد سكربت Node بلا تبعيات خارجية؛ وEdge يستورد `zod` بخريطة استيراد Deno.

---

## 3) بنية المجلدات

**الوضع الحالي:** وثائق فقط.

```
azib-backend/
├─ AGENT_RULES.md · PROJECT_CONTEXT.md · DEVELOPMENT_PROGRESS.md · README.md
└─ docs/ DECISIONS · DATABASE_SCHEMA · SUPABASE_PROJECT_SETUP
```

**المخطّط (AD09.2/AD09.3 — لا يُخلق الآن):**

```
azib-backend/
├─ .env.example                  # عام فقط
├─ .gitignore · .nvmrc
├─ supabase/
│  ├─ config.toml                # [auth.mfa.totp] مفعّل صراحةً · private غير مكشوف
│  ├─ migrations/0001…00NN.sql   # صغيرة مرتّبة · لا تعديل لمنفَّذة
│  ├─ seed.sql                   # مولَّد · محروس fail-closed · idempotent
│  ├─ functions/
│  │  ├─ _shared/{contracts,schemas,auth,audit,http}.ts
│  │  ├─ invite-staff/index.ts · assign-role/index.ts · verify-audit-chain/index.ts
│  │  └─ deno.json               # imports: { "zod": "npm:zod@4.6.7" }
│  └─ tests/00…NN_*.sql          # pgTAP
├─ contracts-vendor/             # 10 وحدات · مولَّدة · checksum · لا تحرير يدوي
├─ scripts/{sync-contracts,check-contracts-vendor,generate-seed}.mjs
└─ .github/workflows/db-tests.yml
```

---

## 4) الوظائف المكتملة

| # | الوظيفة | الجزء | ملاحظات |
|---|---|---|---|
| 1 | **7 ملفات وثائق** بمحتوى فعلي | AD09.1 | حوكمة + ERD + دليل إنشاء. |
| 2 | **تثبيت حدود الطبقات الثلاث** | AD09.1 | 13 جدولاً للطبقة 0 · صفر جدول تطبيق. |
| 3 | **تثبيت التصحيحات الأمنية الخمسة** | AD09.1 | RESTRICTIVE · private DEFINER · revoke+grant · لا FORCE · سلسلة بقفل وقيد. |
| 4 | **تثبيت مجموعة الـvendor (10 وحدات)** | AD09.1 | مغلقة تحت الاستيراد · البراميل الثلاثة للقراءة فقط. |

> لا شيء آخر مكتمل. **لا كود ولا مهاجرات ولا دوال ولا اختبارات ولا CI.**

---

## 5) غير المكتملة

- **AD09.2 وAD09.3 لم يبدآ.** ولا AD25/AD26/AD31 ولا Mobile P18.
- **لا `config.toml` ولا مهاجرات ولا `seed.sql` ولا Edge ولا pgTAP ولا CI.**
- **لا مشروع Supabase سحابي** (قرار المالك) ⇒ **لا `service_role` ولا URL حقيقي**.
- **لا أنواع مولَّدة** — `gen types typescript --local` يُنتج في CI ويُرفع artifact في **AD09.3**.
- **قرارات بشرية معلّقة** (§8 B4) — لا قيمة افتراضية معتمدة.

---

## 6) الخدمات المتصلة

> **لا شيء متصل.** لا مشروع سحابي، لا مزوّد دفع، لا بريد، لا Push، لا تخزين.
> `.env.example` (AD09.2) سيحمل **متغيرات عامة فقط**. **المفتاح الخدمي في Secrets/Edge حصراً** ولا يدخل المستودع ولا سجلات CI.

---

## 7) الخدمات التجريبية

> **لا بذرة ولا موك بعد.** البذرة المخطّطة **مولَّدة من الكتالوج** و`data_origin='demo'` و**مرفوضة افتراضياً** بحارس fail-closed.
> لا بذرة إنتاجية إطلاقاً؛ وصف `environment` يُدرجه المُشغّل صراحةً ولا تُنشئه مهاجرة.

---

## 8) المشكلات المعروفة

| # | المشكلة | التأثير | الحالة | ملاحظات |
|---|---|---|---|---|
| B1 | لا `config.toml` ولا مهاجرات | لا قاعدة ولا تحقق | Open | AD09.2. |
| B2 | لا Edge ولا pgTAP ولا CI | لا فرض مُختبَر | Open | AD09.2/AD09.3. |
| B3 | لا مشروع سحابي | لا ربط فعلي | **Accepted (مقصود)** | قرار المالك؛ التأجيل إلى AD26/AD31. |
| B4 | قرارات بشرية معلّقة | مدة JIT · الاحتفاظ · مهلة الخمول · نصاب اللجنة · مصفوفة الأدوار النهائية | Open | **لا يخترعها الوكيل**؛ مرجعها `azib-admin/docs/PRODUCT_POLICIES.md`. |
| B5 | **مفاتيح `config.toml` غير متحققة** | `[db.seed]` واسم مفتاح تعطيل البذر · `[api] schemas` | Open | **مطلوب مقتطف قبل AD09.2** (§9). |
| B6 | **`supabase migration up` غير متحقق** | تطبيق مهاجرات دون بذر في CI | Open | مطلوب `--help` قبل AD09.2. |
| B7 | **Admin API للدعوة غير متحقق** | `inviteUserByEmail` مقابل `generateLink` | Open | **حاجز لـAD09.3** لا لـAD09.2. |
| B8 | لا أنواع مولَّدة | لا عقد أنواع للقاعدة | Open | artifact في AD09.3. |
| B9 | ازدواج محتمل للعقود | vendor مصغّر مقابل الحزمة | **Accepted (معلن)** | 10 وحدات + checksum؛ التحديث بالسكربت فقط. |
| B10 | لا `FORCE` على `staff_role_assignments` | مالك الجدول يتجاوز RLS في دالة DEFINER | **Accepted (مقصود)** | البديل يُنتج `42P17`؛ مُختبَر في AD09.3. |
| B11 | طبقتا 1 و2 غير مبنيتين | لا جداول تطبيق | Open | P18 المعدّل وAD25. |

---

## 9) الخطوة التالية

**AD09.2 — التهيئة والمهاجرات والبذرة والCI.** يعتمد على AD09.1 وقد اكتملت وثائقه.

**المطلوب لبدء AD09.2:** إشارة المالك **+ مخرجات التحقق B5 وB6** (مقتطف `config.toml` و`supabase migration up --help`). **B7 حاجز لـAD09.3 فقط.**

**نطاق AD09.2:** `.gitignore` · `.nvmrc` · `.env.example` · `config.toml` (TOTP مفعّل صراحةً · `private` غير مكشوف) · مهاجرات الامتدادات والـenums والجداول الـ13 والدوال والسياسات والمنح والـtriggers · `generate-seed.mjs` + `seed.sql` · `db-tests.yml` بـCLI **3.6.0**.

**نطاق AD09.3:** `contracts-vendor` + `sync-contracts.mjs` + `check-contracts-vendor.mjs` · `_shared` + `deno.json` · الدوال الثلاث · **اختبارات pgTAP كاملة** · `gen types --local` كـartifact.

**🔴 دروس ملزمة موروثة:** `EALLOWGIT` حاجز بيئة لا عيب كود ⇒ **لا اعتماد Git ولا تعطيل ضابط** · وسمان على التزام واحد طبيعية ⇒ `git tag --points-at` · الكود المولَّد يُستثنى من الفحص ولا تُقشَر لافتاته · دفتر الأعداد من المقيس لا التقدير · **أي خطر مُعلَن يستطيع إسقاط مجموعة فهو حاجز**.
