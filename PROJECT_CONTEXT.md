# PROJECT_CONTEXT — السياق الدائم لمستودع azib-backend

> يُقرأ في بداية كل مرحلة ويُحدَّث في نهايتها قبل إعلانها Done.
> **مستودع عام:** لا أسرار ولا بيانات شخصية حقيقية.

آخر تحديث: **AD09 — Backend Foundation (مغلقة رسمياً — 2026-12-17).**
CI أخضر بالكامل بتقرير المالك: **16 مهاجرة (0001–0016)** · **pgTAP: Files=15 · Tests=53 · Result: PASS** · **`deno check` للدوال الثلاث أخضر** · **حارس `contracts-vendor`: 10 وحدات + manifest سليم** · **`supabase gen types typescript --local` أُنتج ورُفع artifact** · **workflow واحد** · **لا مفاتيح في السجلات**.
**بوابات G1–G5 مغلقة**؛ **G6** تُغلق بعد دمج هذا التوثيق ووضع المالك وسم `gate-G6`.
**قيد صادق:** **لا مشروع Supabase سحابي** — التحقق على الـstack المحلي في CI، والإنشاء مؤجّل إلى **AD26/AD31**.
**قيد صادق:** **الدوال الثلاث لم تُستدعَ HTTPياً بعد** — typecheck فقط؛ اختبار runtime في AD25/AD26.

---

## 1) القرارات التقنية

| القرار | القيمة المعتمدة | الحالة | المرجع |
|---|---|---|---|
| ملكية الطبقة | Schema · المهاجرات · RLS · Edge · التدقيق هنا فقط | مُعتمد | ADR-0001 |
| **نطاق AD09** | **الطبقة 0 فقط — 13 جدولاً · صفر جدول تطبيق** | مُعتمد | ADR-0002 |
| استهلاك العقود | **vendor مصغّر 10 وحدات + checksum** · مولّد يقرأ clone شقيقاً · **لا اعتماد Git** | مُعتمد | ADR-0003 |
| **aal2** | سياسة **`AS RESTRICTIVE`** على كل جدول · `(select auth.jwt()->>'aal') = 'aal2'` | مُعتمد | ADR-0004 |
| دوال الصلاحية | سكيما **`private` غير مكشوفة** · `SECURITY DEFINER` · `SET search_path = ''` · أسماء مؤهّلة | مُعتمد | ADR-0004 |
| تفويض Edge | **عميلان في `invite-staff`** · مناظير `my_*` بـ`security_invoker = true` | مُعتمد | ADR-0004 |
| المنح | **revoke ثم منح صريح** · `anon` صفر منح · **`staff_profiles` SELECT فقط** · اختبار منح | مُعتمد | ADR-0005 |
| **FORCE RLS** | **ممنوع على `staff_role_assignments`** (دورة `42P17`) | مُعتمد | ADR-0006 |
| سلسلة التدقيق | `UNIQUE(prev_hash)` + قفل استشاري + 64 صفراً + REVOKE + trigger · **دالة حمولة واحدة مشتركة** | مُعتمد | ADR-0007 |
| حارس البذر | داخل SQL · **fail-closed** · idempotent · صف `environment` لا تُنشئه مهاجرة | مُعتمد | ADR-0008 |
| التهيئة | **`config.jsonc`** (CLI 3.6.0) · `auto_expose_new_tables=false` · `db.seed.enabled=false` · TOTP مفعّل صراحةً | مُعتمد | ADR-0008 |
| مشروع سحابي | **لا مشروع في AD09** · stack محلي في CI · الإنشاء في AD26/AD31 | مُعتمد | ADR-0008 |
| قياس pgTAP | `is_empty` للمنع بـusing · `throws_ok('42501')` للمنح/check · **`returning` لا `lives_ok`** | مُعتمد | ADR-0009 |
| **مدة الدعوة** | **7 أيام كسياسة خادم قابلة للتغيير** · trigger يتجاوز قيمة العميل | مُعتمد | **ADR-0010** |
| **CI** | **workflow واحد** · `cancel-in-progress` · `deno check` قبل Docker · **عمر تبعية Deno محترم** | مُعتمد | **ADR-0011** |
| **حاضنة pgTAP** | سكيما `tests` + منح · **توكيدات TAP عليا لا داخل `DO`** · البذر قبل pgTAP | مُعتمد | **ADR-0012** |
| **منح دوال جديدة** | **بمهاجرة جديدة (0016)** — لا تعديل لمهاجرة منفَّذة | مُعتمد | **ADR-0013** |
| MFA | **TOTP فقط** (مجاني) · Phone MFA مدفوع ⇒ غير مستخدم | مُعتمد | HRD §1 #11 |
| pgtap | يُنشئه مُشغّل الاختبارات — **لا مهاجرة إنتاج** | مُعتمد | ADR-0009 |

### 1.1 الحقائق المتحققة من التوثيق الرسمي (بتحقق المالك)

| الحقيقة | القيمة |
|---|---|
| `aal` | **`aal1` / `aal2` فقط** · claim مطلوب · القراءة `(select auth.jwt()->>'aal')` |
| نوع السياسة | **`AS RESTRICTIVE` إلزامي** — Permissive تُدمَج بـ`OR` ولا تفرض aal2 |
| TOTP | مجاني ومُمكَّن على كل المشاريع افتراضياً · **Phone MFA مدفوع** |
| واجهات MFA | `mfa.enroll` · `mfa.challenge` · `mfa.verify` · `mfa.getAuthenticatorAssuranceLevel` |
| **`config`** | **`[auth.mfa.totp] enroll_enabled/verify_enabled` افتراضهما `false`** ⇒ تفعيلهما صراحةً إلزامي وإلا **aal2 غير قابل للوصول** |
| `[auth.mfa]` | `max_enrolled_factors` افتراضه **10** |
| pgTAP | `supabase test db` · حد أدنى CLI **v1.11.4** · `supabase/tests/*.sql` · `create extension pgtap with schema extensions` |
| Deno | التبعيات بـ`npm:` أو `jsr:` |
| **Admin API** | **`generateLink({ type:'invite', email, options? })`** يُنشئ المستخدم · **لا يرسل بريداً** · يُعيد `properties.hashed_token` · `options` متداخلة (`data`/`redirectTo`) |
| `inviteUserByEmail` | **مرفوض** — يرسل بريداً ولا يُعيد رمزاً ⇒ يستلزم اختراع `token_hash` |
| **CLI 3.6.0** | **يولّد `config.jsonc` لا `config.toml`** |
| `db reset` | `--no-seed` · `--sql-paths` (قابل للتكرار، نسبي إلى `supabase/`، يفرض البذر) |

### 1.2 Enums — مولّدة لا مكتوبة

**من contracts (يقارنها pgTAP حرفياً):** `admin_role` (12) · `module_key` (17) · `sod_action` (4) · `sod_rule_kind` (5) · `data_origin` (2).
**محلية معلَنة (بنيوية لا سياسة):** `staff_status` · `invitation_status` · `access_grant_status` · `policy_version_status` · `login_event_outcome`.

---

## 2) إصدارات الأدوات

> **المصدر: `ad09-scan.txt` (تشغيل فعلي) + `db-tests.yml` + `package.json` المرفق للعقود.** لا رقم من الذاكرة.

| الأداة | الإصدار | مصدر التحقق |
|---|---|---|
| Node.js | **v26.14.0** | `ad09-scan.txt §A` |
| npm | **12.2.3** | `ad09-scan.txt §A` |
| Docker | موجود (`/usr/bin/docker`) | `ad09-scan.txt §A` |
| **Supabase CLI** | **3.6.0** — مثبّت دقيقاً في CI، **لا `latest`** | `ad09-scan.txt §B` + `db-tests.yml` |
| **Deno (CI)** | **`v2.x`** (`denoland/setup-deno@v2`) | `db-tests.yml` |
| zod (Edge عبر `npm:`) | **4.6.7** | `ad09-scan.txt §C` |
| `@supabase/supabase-js` (Edge عبر `npm:`) | **2.120.1** | `.d.ts` للحزمة المثبتة (تحقق المالك) |
| azib-contracts | **v0.1.0** · SHA `72ba151e8c96fe8d87c5b757af6ebe2870ef2e54` | `ad09-scan.txt §C` |
| **Postgres** | **17.12.0.006** | صورة `supabase/postgres` في سجل CI · `config.jsonc: major_version=17` |
| **GoTrue** | **v2.199.0** | صورة `supabase/gotrue` في سجل CI |
| **PostgREST** | **v16.7** | صورة `supabase/postgrest` في سجل CI |
| **Edge runtime** | **v1.81.0** | صورة `supabase/edge-runtime` في سجل CI |
| **pg_prove** | **3.36** | صورة `supabase/pg_prove` في سجل `supabase test db` |
| pgTAP | يُثبّته الـstack كامتداد | الإصدار يُقرأ من `select extversion` عند الحاجة |

> **PG17 مؤكَّد ⇒ `security_invoker = true` مدعوم** (يتطلب PG15+). بند AD09.2 المفتوح بذلك **مُغلق بالأدلة**.
> **إصدار امتداد `pgtap` نفسه** ما زال غير مقروء — يُقرأ بـ`select extversion from pg_extension where extname='pgtap'` عند الحاجة. **لا رقم مخترع.** 

**لا `package.json` في هذا المستودع.** المولّد والحارس سكربتات Node بلا تبعيات خارجية؛ وEdge يستورد عبر خريطة استيراد Deno.

---

## 3) بنية المجلدات (الفعلية بعد AD09)

```
azib-backend/
├─ AGENT_RULES.md · PROJECT_CONTEXT.md · DEVELOPMENT_PROGRESS.md · README.md
├─ .gitignore · .nvmrc · .env.example          # عام فقط
├─ docs/ DECISIONS · DATABASE_SCHEMA · SUPABASE_PROJECT_SETUP
├─ supabase/
│  ├─ config.jsonc                           # CLI 3.6.0 · TOTP مفعّل · private غير مكشوفة
│  ├─ migrations/0001…0016.sql               # 16 مهاجرة · لا تعديل لمنفَّذة
│  │   0001 extensions + private schema
│  │   0002 enums (مولَّدة) · 0003 local enums
│  │   0004 identity (6) · 0005 governance (3) · 0006 audit+settings (4)
│  │   0007 private functions · 0008 RLS + aal2 · 0009 policies · 0010 grants
│  │   0011 audit chain · 0012 SoD triggers · 0013 views (security_invoker)
│  │   0014 invitation TTL policy · 0015 audit payload + verify
│  │   0016 EXECUTE grant on private.audit_chain_payload
│  ├─ seed.sql                               # مولَّد · fail-closed · idempotent
│  ├─ ci/environment.sql                     # bootstrap محلي/CI — ليس مهاجرة
│  ├─ functions/
│  │   ├─ deno.json                          # zod 4.6.7 · supabase-js 2.120.1
│  │   ├─ _shared/{contracts,schemas,clients,http,authorize}.ts
│  │   └─ invite-staff/ · assign-role/ · verify-audit-chain/
│  └─ tests/0000…0014_*.sql                  # 15 ملف pgTAP · 53 توكيداً
├─ contracts-vendor/                         # 10 وحدات + manifest.json · مولَّد · لا تحرير يدوي
├─ scripts/{sync-contracts,check-contracts-vendor,generate-seed}.mjs
├─ build/database.types.ts                   # artifact في CI (غير ملتزَم)
└─ .github/workflows/db-tests.yml            # workflow واحد
```

**قواعد ثابتة:** كل استيراد داخل `contracts-vendor` نسبي · الخارجي المسموح `zod`/`vitest` فقط · **لا React/DOM/Supabase في الحزمة** · **لا حالة عامة متغيرة** · `private` غير مكشوفة · كل VIEW بـ`security_invoker = true`.

---

## 4) الوظائف المكتملة

| # | الوظيفة | الجزء | ملاحظات |
|---|---|---|---|
| 1 | **7 ملفات حوكمة وتصميم** بمحتوى فعلي | AD09.1 | حوكمة + ERD + دليل إنشاء · 9 ADRs. |
| 2 | **تثبيت حدود الطبقات الثلاث** | AD09.1 | 13 جدولاً · صفر جدول تطبيق. |
| 3 | **`config.jsonc` من `supabase init`** | AD09.2 | `auto_expose_new_tables=false` · `db.seed.enabled=false` · **TOTP مفعّل صراحةً**. |
| 4 | **16 مهاجرة** | AD09.2/3 | امتدادات · enums مولَّدة · 13 جدولاً · دوال · RLS · سياسات · منح · triggers. |
| 5 | **`private.has_permission` / `has_role`** | AD09.2 | DEFINER · `search_path=''` · aal2 · نطاق زمني/جغرافي · JIT ساري. |
| 6 | **aal2 RESTRICTIVE على 13 جدولاً** | AD09.2 | Permissive كانت ستُدمَج بـ`OR` ولا تفرض. |
| 7 | **revoke ثم منح صريح** | AD09.2 | `anon` صفر · `staff_profiles` SELECT فقط · لا UPDATE/DELETE/TRUNCATE على التدقيق. |
| 8 | **سلسلة تدقيق** | AD09.2/3 | `UNIQUE(prev_hash)` + قفل استشاري + 64 صفراً + REVOKE + trigger · **حمولة واحدة مشتركة**. |
| 9 | **SoD في القاعدة** | AD09.2 | حصرية Auditor · شخصان · منع منح النفس · سبب إلزامي · نافذة JIT. |
| 10 | **مناظير `my_*`** | AD09.2 | `security_invoker = true` — وسيلة تفويض Edge بلا كشف `private`. |
| 11 | **`seed.sql` مولَّد + حارس fail-closed** | AD09.2 | 12 دوراً · 152 صلاحية · 528 ربطاً · 5 قواعد SoD · **صفر صف مستخدم**. |
| 12 | **اختبار سلبي للحارس في CI** | AD09.2 | `grep "seed refused"` ⇒ يفشل على أي سبب آخر. |
| 13 | **`contracts-vendor` 10 وحدات + checksum** | AD09.3 | `sync-contracts` يتحقق بـ`git tag --points-at`. |
| 14 | **الدوال الثلاث + `_shared` + `deno.json`** | AD09.3 | **`deno check` أخضر** · عميلان في `invite-staff` · `hashed_token` كما هو. |
| 15 | **مدة الدعوة 7 أيام كسياسة خادم** | AD09.3 | `policy_versions` + `system_settings` + trigger يتجاوز قيمة العميل. |
| 16 | **`public.verify_audit_chain()`** | AD09.3 | `security invoker` + فحص `audit.integrity.verify` داخلياً. |
| 17 | **15 ملف pgTAP / 53 توكيداً** | AD09.3 | حاضنة `tests` + منح · توكيدات عليا. |
| 18 | **workflow واحد + artifact أنواع** | AD09.3 | `cancel-in-progress` · `deno check` قبل Docker · حجب مخرجات `start`. |
| 19 | **0016 منح EXECUTE بمهاجرة جديدة** | AD09.3 | **لم تُعدّل 0015**. |

---

## 5) غير المكتملة

- **الصف التالي: P18 في `azib-mobile` (الطبقة 1).** ثم **AD25** (الطبقة 2 + RLS/Edge النهائي).
- **الدوال الثلاث لم تُستدعَ HTTPياً** — runtime في AD25/AD26.
- **لا مشروع سحابي** ⇒ لا `link` ولا `db push` ولا `secrets set`.
- **الطبقتان 1 و2 غير مبنيتين** — لا جداول تطبيق ولا جداول إدارة.
- **قرارات بشرية معلّقة** (§8 B4) — **مدة الدعوة وحدها محسومة**.
- **COI ذو العلاقة** غير قابل للتقييم بلا مصدر علاقات.
- **لا ذرّية بين Auth API والقاعدة** — التعويض معلن لا مُصلَح.

---

## 6) الخدمات المتصلة

> **لا شيء متصل.** لا مشروع Supabase سحابي، لا مزوّد دفع، لا تخزين، لا بريد، لا Push.
> `.env.example` **عام فقط** (`SUPABASE_PROJECT_REF` · `SUPABASE_URL`).
> **المفتاح الخدمي في Edge Secrets / GitHub Secrets حصراً** — لا في المستودع ولا الوثائق ولا سجلات CI.
> **مخرجات `supabase start` محجوبة عند النجاح ومُفلترة عند الفشل** (تطبع مفاتيح محلية).

---

## 7) الخدمات التجريبية

> **البذر كتالوجي فقط:** أدوار · صلاحيات · ربط · قواعد SoD. **صفر صف مستخدم · صفر PII.**
> جداول الكتالوج لا تحمل `data_origin` (ليست بيانات مستخدم)؛ أي صف مستخدم لاحقاً **`data_origin='demo'` إلزامي**.
> **الحارس fail-closed:** صف `environment` مفقود أو `NULL` أو `is_production=true` ⇒ **رفض**. لا مهاجرة تُنشئه.

---

## 8) المشكلات المعروفة

| # | المشكلة | التأثير | الحالة | ملاحظات |
|---|---|---|---|---|
| B1 | لا تهيئة ولا مهاجرات | — | **Closed (AD09.2)** | `config.jsonc` + 16 مهاجرة. |
| B2 | لا Edge ولا pgTAP ولا CI | — | **Closed (AD09.3)** | 3 دوال · 15/53 · workflow واحد. |
| B3 | لا مشروع سحابي | لا ربط فعلي | **Accepted (مقصود)** | AD26/AD31. |
| B4 | قرارات بشرية معلّقة | مدة JIT · مهلة الخمول · الاحتفاظ · نصاب اللجنة · مصفوفة الأدوار · سياسة التصدير | Open | **مدة الدعوة وحدها محسومة (7 أيام · ADR-0010)**. |
| B5 | مفاتيح التهيئة غير متحققة | — | **Closed (AD09.2)** | `config.jsonc` من `supabase init` بـCLI 3.6.0. |
| B6 | `migration up` غير متحقق | — | **Closed (AD09.2)** | استُخدم `db reset --no-seed` / `--sql-paths` من الـhelp الفعلي. |
| B7 | Admin API للدعوة غير متحقق | — | **Closed (AD09.3)** | `generateLink({type:'invite'})` من `.d.ts` · `inviteUserByEmail` مرفوض. |
| B8 | لا أنواع مولَّدة | — | **Closed (AD09.3)** | `gen types --local` artifact في CI. |
| B9 | ازدواج الـvendor مع الحزمة | 10 وحدات مكررة | **Accepted (معلن)** | التحديث بالسكربت فقط · checksum يحرسه. |
| B10 | لا FORCE على `staff_role_assignments` | مالك الجدول يتجاوز RLS في DEFINER | **Accepted (مقصود)** | البديل `42P17` · مُختبَر أن القراءة تكتمل. |
| B11 | الطبقتان 1 و2 غير مبنيتين | لا جداول تطبيق/إدارة | Open | P18 وAD25. |
| **B12** | **الدوال لم تُستدعَ HTTPياً** | لا إثبات runtime | Open | **typecheck فقط** ⇒ AD25/AD26. |
| **B13** | **لا ذرّية Auth↔DB** | انهيار بينهما يترك يتيماً | Open | تعويض `admin.deleteUser` مُنفَّذ؛ الذرّية غير ممكنة عبر نظامين. |
| **B14** | **COI ذو العلاقة غير قابل للتقييم** | `relatedPartyIds` فارغة دائماً | Open | لا جدول علاقات ⇒ AD25. |
| **B15** | **نافذة عمر تبعية Deno** | `deno check` فشل مؤقتاً ثم نجح | **Accepted (محترم)** | **لم يُعطّل الضابط**؛ انتُظر انقضاء النافذة. |
| **B16** | **نتائج TAP تُهدر داخل `DO`** | توكيدات لا تُعدّ | **Closed (AD09.3)** | جدول مؤقت + توكيدات عليا (ADR-0012). |
| **B17** | **`build/` غير متجاهَل في `.gitignore`** | أنواع مولَّدة قد تُلتزَم سهواً | Open | يُضاف سطر `build/` في أول مرحلة كود لاحقة. |

---

## 9) الخطوة التالية

**الصف التالي من جدول التشابك: P18 في `azib-mobile` — الطبقة 1 (جداول الموبايل).** ثم AD25 (الطبقة 2 + RLS/Edge النهائي) وAD26/AD31 (الربط والنشر).

**المطلوب لبدء P18:** **دمج وثائق AD09 + وسم `gate-G6` على `azib-backend` + إشارة البدء من المالك.** لا بوابة أخرى.

**نطاق P18 المتوقع:** جداول الطبقة 1 في **`azib-mobile`** · RLS لكل نطاق · تخزين دائم · مزامنة ذرّية · استهلاك `azib-contracts` كمصدر أنواع · **لا تعديل لأعمدة تستهلكها العقود دون إصدار جديد**.

**🔴 دروس AD09 المُلزِمة:** **`FOREACH … IN ARRAY` يحتاج متغيّر مصفوفة لا `SELECT` مباشراً** · **نتائج TAP تُهدر داخل `DO` ⇒ توكيدات عليا** · **CLI 3.6.0 يولّد `config.jsonc`** · **الاختبار السلبي يحتاج `grep` على سبب الرفض** · **مخرجات `supabase start` تحوي مفاتيح ⇒ حجب/فلترة** · **منح دالة جديدة بمهاجرة جديدة** · **لا تعطيل ضابط سلسلة توريد (Deno/npm) لتحصيل الأخضر** · **`order by r.seq` داخل حلقة `FOR r IN SELECT *` غامض ⇒ `order by seq`**.
