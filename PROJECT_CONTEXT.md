# PROJECT_CONTEXT — السياق الدائم لمستودع azib-backend

> يُقرأ في بداية كل مرحلة ويُحدَّث في نهايتها قبل إعلانها Done.
> **مستودع عام:** لا أسرار ولا بيانات شخصية حقيقية.

آخر تحديث: **P18a مغلقة + إصلاح `0050` العابر (2026-12-17).**
CI أخضر بتقرير المالك: **50 مهاجرة (0001–0050)** · **pgTAP: Files=38 · Tests=175 · Result: PASS** · **`deno check` للدوال الإحدى عشرة أخضر** · **حارس `contracts-vendor` سليم بالإغلاق الانتقالي** · **`gen types --local` artifact** · **workflow واحد** · **لا مفاتيح في السجلات**.
**جداول `public`: 57** = 13 طبقة 0 + **43 طبقة 1** + 1 بنية تحتية (`webhook_events`).
**الوسم `gate-G7a1` موضوع** بعد `0050` (و`gate-G7a` قبله). **G1–G6 وG7a مغلقة.**
**قيد صادق:** **لا مشروع Supabase سحابي** — التحقق على الـstack المحلي في CI، والإنشاء مؤجّل إلى **AD26/AD31**.
**قيد صادق:** **الدوال الإحدى عشرة لم تُستدعَ HTTPياً بعد** — typecheck فقط؛ runtime في AD25/AD26.
**🔴 قيد أمني جديد:** بعد `0050`، **إخفاء الصفوف المؤرشفة خرج من RLS** وصار **تضييق قراءة في مهايئات الموبايل** (§8 B28 · ADR-0022).

---

## 1) القرارات التقنية

| القرار | القيمة المعتمدة | الحالة | المرجع |
|---|---|---|---|
| ملكية الطبقة | Schema · المهاجرات · RLS · Edge · التدقيق هنا فقط | مُعتمد | ADR-0001 |
| نطاق AD09 | الطبقة 0 — 13 جدولاً | مُعتمد | ADR-0002 |
| **ملكية الطبقة 1** | **هنا** لا في `azib-mobile` | مُعتمد | ADR-0021 |
| استهلاك العقود | vendor بالإغلاق الانتقالي: **18 مدخلاً ⇒ 28 وحدة (56 ملفاً)** · لا اعتماد Git | مُعتمد | ADR-0003 |
| **aal2** | `AS RESTRICTIVE` على **الطبقة 0 فقط** · الطبقة 1 بلا aal2 | مُعتمد | ADR-0004 · ADR-0014 |
| دوال الصلاحية | `private` غير مكشوفة · DEFINER · `search_path = ''` | مُعتمد | ADR-0004 |
| تفويض Edge | عميلان حيث يلزم · `my_*` بـ`security_invoker = true` | مُعتمد | ADR-0004 |
| المنح | revoke ثم منح صريح · **منح عمودية للحالات** | مُعتمد | ADR-0005 · ADR-0016 |
| **FORCE RLS** | **ممنوع** على جدول تقرأه مساعدة DEFINER | مُعتمد | ADR-0006 |
| سلسلة التدقيق | `UNIQUE(prev_hash)` + قفل استشاري + 64 صفراً + REVOKE + trigger | مُعتمد | ADR-0007 |
| حارس البذر | داخل SQL · fail-closed · idempotent | مُعتمد | ADR-0008 |
| التهيئة | `config.jsonc` (CLI 3.6.0) · TOTP مفعّل صراحةً | مُعتمد | ADR-0008 |
| مشروع سحابي | لا مشروع · stack محلي في CI | مُعتمد | ADR-0008 |
| قياس pgTAP | `throws_ok('42501')` للمنع بمنح · `returning` لا `lives_ok` | مُعتمد | ADR-0009 |
| مدة الدعوة | **7 أيام كسياسة خادم قابلة للتغيير** | مُعتمد | ADR-0010 |
| CI | workflow واحد · `cancel-in-progress` · `deno check` قبل Docker | مُعتمد | ADR-0011 |
| حاضنة pgTAP | سكيما `tests` + منح · توكيدات عليا لا داخل `DO` | مُعتمد | ADR-0012 |
| منح دوال جديدة | **بمهاجرة جديدة** — لا تعديل لمنفَّذة | مُعتمد | ADR-0013 |
| خريطة الإسقاط | **34 عقداً ⇒ 43 جدولاً** · جدول واحد لكل كيان | مُعتمد | ADR-0014 |
| Realtime | **32 منشوراً / 12 محجوباً** | مُعتمد | ADR-0014 |
| المناظير العامة | استثناء معلَن من `security_invoker` | مُعتمد | ADR-0015 |
| الذرّية | **7 RPCs `SECURITY DEFINER`** في P18a.3 | مُعتمد | ADR-0016 |
| HMAC خادمي | Pepper في Secrets · الخام عابر | مُعتمد | ADR-0017 |
| الحذف | أرشفة + إخفاء هوية + إبطال | مُعتمد | ADR-0018 |
| webhook | توقيع + منع Replay · NotConnected صادق | مُعتمد | ADR-0019 |
| audit/settings للطبقة 1 | RPC + منظور مقيّد | مُعتمد | ADR-0020 |
| **فلتر الأرشفة** | **من سياسة SELECT إلى قراءة المُهايئ** | مُعتمد | **ADR-0022** |
| MFA | TOTP فقط · Phone MFA مدفوع ⇒ مستبعد | مُعتمد | HRD §1 #11 |

### 1.1 الحقائق المتحققة (بتحقق المالك)

| الحقيقة | القيمة |
|---|---|
| `aal` | `aal1`/`aal2` فقط · `(select auth.jwt()->>'aal')` |
| نوع السياسة | **`AS RESTRICTIVE`** لفرض aal2 |
| TOTP | مجاني · **`enroll_enabled`/`verify_enabled` افتراضهما `false`** ⇒ تفعيلهما حاجز |
| pgTAP | `supabase test db` · `create extension pgtap with schema extensions` |
| Admin API | `generateLink({type:'invite'})` يُنشئ المستخدم · لا بريد · `hashed_token` |
| CLI 3.6.0 | يولّد **`config.jsonc`** · `db reset --sql-paths` قابل للتكرار |
| **Postgres UPDATE** | **يُطبّق شرط SELECT على الصف الجديد** ⇒ `deleted_at is null` في السياسة **يمنع الأرشفة** بـ42501 |
| PG17 | `security_invoker = true` مدعوم |

### 1.2 Enums — 66 نوعاً (32 مولَّدة · 34 محلية معلَنة)

`0002`(5 مولَّدة) · `0003`(5 محلية) · `0017`(10 مولَّدة) · `0018`(5 محلية) · `0028`(17 مولَّدة) · `0029`(24 محلية).
**تصادم مُعالَ:** `disbursement_axis_status`(5) على الطلب مقابل `finance_disbursement_status`(7) على الصرف — **نوعان منفصلان**.

---

## 2) إصدارات الأدوات

| الأداة | الإصدار | مصدر التحقق |
|---|---|---|
| Node.js | **v26.14.0** | `ad09-scan.txt §A` |
| npm | **12.2.3** | `ad09-scan.txt §A` |
| **Supabase CLI** | **3.6.0** — مثبّت دقيقاً | `db-tests.yml` |
| Deno (CI) | `v2.x` | `db-tests.yml` |
| zod (Edge) | `npm:zod@4.6.7` | `deno.json` |
| supabase-js (Edge) | `npm:@supabase/supabase-js@2.120.1` | `deno.json` |
| azib-contracts | **v0.1.0** · SHA `72ba151e8c96fe8d87c5b757af6ebe2870ef2e54` | `manifest.json` |
| **Postgres** | **17.12.0.006** | صورة `supabase/postgres` |
| GoTrue | v2.199.0 | صورة `supabase/gotrue` |
| PostgREST | v16.7 | صورة `supabase/postgrest` |
| Edge runtime | v1.81.0 | صورة `supabase/edge-runtime` |
| pg_prove | 3.36 | سجل `supabase test db` |

**لا `package.json` هنا.** المولّدات والحارس سكربتات Node بلا تبعيات خارجية.

---

## 3) بنية المجلدات

```
azib-backend/
├─ AGENT_RULES.md · PROJECT_CONTEXT.md · DEVELOPMENT_PROGRESS.md · README.md
├─ .gitignore (يحوي build/) · .nvmrc · .env.example
├─ docs/ DECISIONS · DATABASE_SCHEMA · SUPABASE_PROJECT_SETUP
├─ supabase/
│  ├─ config.jsonc
│  ├─ migrations/0001…0050.sql          # 50 · لا تعديل لمنفَّذة
│  │   0001–0016  الطبقة 0 (AD09)
│  │   0017–0026  الطبقة 1: enums · profile/assistance/finance · RLS · grants
│  │   0027–0043  حد الإخفاء · enums النطاقات · 32 جدولاً · مساعدات · مناظير
│  │              Storage · Realtime · audit/settings
│  │   0044–0049  submit · intent · confirm · expire · account · webhook replay
│  │   0050       archival read filter (نقل الفلتر من السياسة إلى القراءة)
│  ├─ seed.sql · ci/environment.sql
│  ├─ functions/ deno.json · _shared/ · 11 دالة
│  └─ tests/0000…0037_*.sql             # 38 ملف pgTAP · 175 توكيداً
├─ contracts-vendor/                    # 28 وحدة (56 ملفاً) + manifest.json
├─ scripts/ sync-contracts · check-contracts-vendor · generate-seed
│           generate-layer1-enums · generate-layer1-part2
└─ .github/workflows/db-tests.yml
```

---

## 4) الوظائف المكتملة

| # | الوظيفة | الجزء | ملاحظات |
|---|---|---|---|
| 1–19 | أساس الطبقة 0 كاملاً | AD09.1–3 | 16 مهاجرة · 15/53 · 3 دوال · سلسلة تدقيق · SoD · حارس بذر. |
| 20–38 | الطبقة 1 كاملاً | P18a.1–3 | **43 جدولاً** · RLS مالك بلا aal2 · منح عمودية · 10 مناظير · 5 حاويات · Realtime · **7 RPCs ذرّية** · HMAC · أرشفة · webhook replay · **38/175**. |
| 39 | **`0050` نقل فلتر الأرشفة** | عابر (P18b) | من سياسات SELECT إلى قراءة المُهايئ · **الملكية وWITH CHECK ومنع الحالات لم تُمسّ** · وسم **`gate-G7a1`**. |

---

## 5) غير المكتملة

- **الصف التالي في هذا المستودع: AD25** (الطبقة 2 + RLS/Edge النهائي). و**P19 في الموبايل** هو صف التشابك التالي.
- **الدوال الإحدى عشرة لم تُستدعَ HTTPياً** — runtime في AD25/AD26.
- **لا مشروع سحابي** ⇒ لا `link` ولا `db push` ولا `secrets set` ولا جدولة.
- **الطبقة 2 غير مبنية** — لا جداول إدارة ولا مصدر علاقات لـCOI.
- **`0050` بلا اختبار pgTAP جديد** — الأرشفة مُثبتة بحاضنة الموبايل فقط.
- **قرارات بشرية معلّقة** — مدة الدعوة وحدها محسومة.

---

## 6) الخدمات المتصلة

> **لا شيء متصل.** لا مشروع سحابي، لا مزوّد دفع، لا بريد، لا SMS، لا Push، لا جدولة.
> `.env.example` **عام فقط**. **المفتاح الخدمي وPepper وسرّ الـcron وسرّ الـwebhook في Edge Secrets / GitHub Secrets حصراً.**
> **مخرجات `supabase start` محجوبة عند النجاح ومُفلترة عند الفشل.**

---

## 7) الخدمات التجريبية

> **البذر كتالوجي فقط:** 12 دوراً · 152 صلاحية · 528 ربطاً · 5 قواعد SoD. **صفر صف مستخدم · صفر PII.**
> **الحارس fail-closed** · **`locations` بلا بذر** (#29).
> **المناظير العامة تفرض `data_origin='real'`** ⇒ لا رقم تجريبي في أي سطح عام.
> **`ci/contracts-fixture.sql`** (يكتبه workflow الموبايل) يزرع **صف كتالوج واحد** محلياً فقط — **ليس مهاجرة ولا في هذا المستودع**.

---

## 8) المشكلات المعروفة

| # | المشكلة | التأثير | الحالة | ملاحظات |
|---|---|---|---|---|
| B1–B2 | لا تهيئة/مهاجرات/Edge/CI | — | **Closed (AD09)** | — |
| B3 | لا مشروع سحابي | لا ربط فعلي | **Accepted (مقصود)** | AD26/AD31. |
| B4 | قرارات بشرية معلّقة | JIT · خمول · احتفاظ · نصاب · أدوار · تصدير | Open | مدة الدعوة وحدها محسومة. |
| B5–B8 | تهيئة/`migration up`/Admin API/أنواع | — | **Closed (AD09)** | — |
| B9 | ازدواج الـvendor | 28 وحدة مكررة | **Accepted (معلن)** | التحديث بالسكربت فقط. |
| B10 | لا FORCE RLS | مالك الجدول يتجاوز RLS في DEFINER | **Accepted (مقصود)** | البديل `42P17`. |
| B11 | الطبقة 2 غير مبنية | لا جداول إدارة | Open | AD25. |
| B12 | الدوال الـ11 لم تُستدعَ HTTPياً | لا إثبات runtime | Open | AD25/AD26. |
| B13 | لا ذرّية Auth↔DB | انهيار بينهما يترك يتيماً | Open | تعويض `deleteUser` مُنفَّذ. |
| B14 | COI ذو العلاقة | `relatedPartyIds` فارغة | Open | AD25. |
| B15 | نافذة عمر تبعية Deno | تأخير فحص مؤقت | **Accepted (محترم)** | لم يُعطّل الضابط. |
| B16–B17 | TAP داخل `DO` · `build/` | — | **Closed** | — |
| B18 | ثلاثة مسارات كتابة بلا دالة | اعتراض/سحب/`updateStatus` | Open | لم تُضعف المنح. |
| B19 | `notifications.create` | — | **Closed (P18b.1)** | INSERT ممنوح للمالك نصّياً في `0039`. |
| B20–B21 | مفاتيح حدود الوظائف · حدود السيرة | مُسقَطة/مستعارة | Open | fail-closed لا تخمين. |
| B22 | إبطال جلسات Auth | غير منفَّذ | Open | واجهة Admin غير متحققة. |
| B23–B24 | `locations` بلا بذر · نافذة الاحتفاظ | — | Open | #29 · يحجب AD27. |
| B25–B26 | استثناء المناظير · 12 محجوباً عن Realtime | — | **Accepted (معلن)** | ADR-0015/0014. |
| B27 | حدود التخزين مكتوبة في `0041` لا مولَّدة | ترقية العقود لا تحدّثها | Open | تحديث بمهاجرة جديدة. |
| **B28** | **🔴 إخفاء المؤرشف خرج من RLS** | تضييق قراءة لا ضابط أمان | **Accepted (معلن)** | **صف مؤرشف مقروء لمالكه عبر API مباشر** (ADR-0022). |
| **B29** | **`0050` بلا اختبار pgTAP جديد** | 38/175 كما هي | Open | الأرشفة مُثبتة بحاضنة الموبايل ⇒ اختبار backend لاحق. |
| **B30** | **مسارات مرفوضة في المهايئات** | 13 مساراً Forbidden/NotConnected | Open | عدّاد مشاهدات · volunteers.delete · volunteerTasks.create · reportMessage · تمهيد العرس · serviceRequest · purge · submit(id) · audit reads. |

---

## 9) الخطوة التالية

**صف التشابك التالي: P19 (Security) في `azib-mobile`.** وصف هذا المستودع التالي: **AD25** (الطبقة 2 + RLS/Edge النهائي)، ثم AD26/AD31.

**المطلوب لبدء AD25:** **وسم `gate-G7b` على الموبايل + إشارة البدء من المالك.** لا بوابة أخرى.

**🔴 دروس ملزمة:** **شرط `deleted_at is null` في سياسة SELECT يمنع الأرشفة** (Postgres يفحص الصف الجديد في UPDATE) ⇒ **الفلتر مكانه القراءة** · **الوسم يجب أن يحوي المهاجرة التي يعتمد عليها الـworkflow** · **المنع بمنح مفقودة ⇒ `throws_ok('42501')`** · **حارس يعتمد `current_user` لا يكون DEFINER** · **توكيدات TAP عليا لا داخل `DO`** · **منح دالة/عمود جديد بمهاجرة جديدة** · **مسار حسّاس بلا دالة ⇒ بند مفتوح لا فتح منح**.
