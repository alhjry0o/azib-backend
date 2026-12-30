# PROJECT_CONTEXT — السياق الدائم لمستودع azib-backend

> يُقرأ في بداية كل مرحلة ويُحدَّث في نهايتها قبل إعلانها Done.
> **مستودع عام:** لا أسرار ولا بيانات شخصية حقيقية.

آخر تحديث: **P19.1 — Security Hardening (طبقة 1) + إصلاح اسم الكائن (2026-12-17).**
CI أخضر بتقرير المالك: **51 مهاجرة (0001–0051)** · **pgTAP: Files=44 · Tests=219 · PASS** · **58 جدولاً** · **11 دالة Edge** (`deno check` أخضر) · **لا مفاتيح في السجلات**.
**جداول `public`: 58** = 13 طبقة 0 + 43 طبقة 1 + `webhook_events` + **`edge_rate_limits`**.
**الوسوم:** `gate-G7a` → **`gate-G7a2`** (التهيئة + الدالة + `0051`) → **`gate-G7a3`** (إصلاح اسم الكائن). **`a3` هو ما يستنسخه workflow الموبايل.**
**قيد صادق:** **لا مشروع Supabase سحابي** — التحقق على الـstack المحلي في CI؛ الإنشاء في **AD26/AD31**.
**قيد صادق:** **`submit-application` و`invite-staff` وأخواتهما لم تُستدعَ HTTPياً** — **`validate-upload` وحدها استُدعيت** من حاضنة الموبايل.

---

## 1) القرارات التقنية

| القرار | القيمة | الحالة | المرجع |
|---|---|---|---|
| ملكية الطبقة | Schema · المهاجرات · RLS · Edge · التدقيق هنا فقط | مُعتمد | ADR-0001 |
| الطبقة 0 | 13 جدولاً | مُعتمد | ADR-0002 |
| ملكية الطبقة 1 | **هنا** لا في الموبايل | مُعتمد | ADR-0021 |
| استهلاك العقود | vendor بالإغلاق الانتقالي (18 مدخلاً ⇒ 28 وحدة/56 ملفاً) · لا Git | مُعتمد | ADR-0003 |
| aal2 | RESTRICTIVE على الطبقة 0 فقط · الطبقة 1 بلا aal2 | مُعتمد | ADR-0004 · ADR-0014 |
| دوال الصلاحية | `private` غير مكشوفة · DEFINER · `search_path=''` | مُعتمد | ADR-0004 |
| المنح | revoke ثم منح صريح · **منح عمودية للحالات** | مُعتمد | ADR-0005 · ADR-0016 |
| FORCE RLS | ممنوع على جدول تقرأه مساعدة DEFINER | مُعتمد | ADR-0006 |
| سلسلة التدقيق | `UNIQUE(prev_hash)` + قفل + 64 صفراً + REVOKE + trigger | مُعتمد | ADR-0007 |
| حارس البذر | fail-closed · idempotent | مُعتمد | ADR-0008 |
| Realtime | 32 منشوراً / 12 محجوباً · **`edge_rate_limits` غير منشور** | مُعتمد | ADR-0014 · ADR-0023 |
| المناظير العامة | استثناء معلَن من `security_invoker` | مُعتمد | ADR-0015 |
| الذرّية | RPCs DEFINER | مُعتمد | ADR-0016 |
| HMAC | Pepper في Secrets · الخام عابر | مُعتمد | ADR-0017 |
| الحذف | أرشفة + إخفاء هوية + إبطال | مُعتمد | ADR-0018 |
| webhook | توقيع + Replay · NotConnected | مُعتمد | ADR-0019 |
| audit/settings للطبقة 1 | RPC + منظور مقيّد | مُعتمد | ADR-0020 |
| فلتر الأرشفة | من سياسة SELECT إلى قراءة المُهايئ | مُعتمد | ADR-0022 |
| **حد المعدل** | **جدول + RPC · خدمي فقط · fail-closed** | مُعتمد | **ADR-0023** |
| **كلمة المرور** | **8 · letters_digits · `secure_password_change=true`** | مُعتمد | **ADR-0024** |
| **اسم الكائن** | **الكامل للتنزيل والحذف · البادئة تفويض فقط** | مُعتمد | **ADR-0025** |

### 1.1 حقائق متحققة
`aal ∈ {aal1,aal2}` · **RESTRICTIVE إلزامي** · TOTP مجاني لكن مفتاحاه `false` افتراضاً · pgTAP بـ`supabase test db` · `generateLink({type:'invite'})` · **CLI 3.6.0 يولّد `config.jsonc`** · **Postgres يفحص شرط SELECT على الصف الجديد في UPDATE** · **PG17 ⇒ `security_invoker` مدعوم** · **psql لا يُبدّل `:'var'` داخل `$$…$$`**.

### 1.2 Enums — 66 نوعاً (32 مولَّدة · 34 محلية معلَنة)
`0002`(5) · `0003`(5) · `0017`(10) · `0018`(5) · `0028`(17) · `0029`(24). **`disbursement_axis_status`(5) ≠ `finance_disbursement_status`(7)**.

---

## 2) إصدارات الأدوات

| الأداة | الإصدار | المصدر |
|---|---|---|
| Node.js | v26.14.0 | `ad09-scan.txt` |
| npm | 12.2.3 | `ad09-scan.txt` |
| Supabase CLI | **3.6.0** مثبّت دقيقاً | `db-tests.yml` |
| Deno (CI) | `v2.x` | `db-tests.yml` |
| zod (Edge) | `npm:zod@4.6.7` | `deno.json` |
| supabase-js (Edge) | `npm:@supabase/supabase-js@2.120.1` | `deno.json` |
| azib-contracts | **v0.1.0** · `72ba151…` | `manifest.json` |
| Postgres | 17.12.0.006 | صورة `supabase/postgres` |
| GoTrue · PostgREST · Edge runtime · pg_prove | v2.199.0 · v16.7 · v1.81.0 · 3.36 | سجل CI |

**إشعار CLI v3.8.0 ظهر — والمثبّت يبقى 3.6.0.** لا ترقية الآن. **لا `package.json` هنا.**

---

## 3) بنية المجلدات

```
azib-backend/
├─ AGENT_RULES.md · PROJECT_CONTEXT.md · DEVELOPMENT_PROGRESS.md · README.md
├─ .gitignore (build/) · .nvmrc · .env.example
├─ docs/ DECISIONS · DATABASE_SCHEMA · SUPABASE_PROJECT_SETUP
├─ supabase/
│  ├─ config.jsonc                  # 8 · letters_digits · secure_password_change
│  ├─ migrations/0001…0051.sql      # 51 · لا تعديل لمنفَّذة
│  │   0050 archival read filter · 0051 edge_rate_limits + consume_rate_limit
│  ├─ seed.sql · ci/environment.sql
│  ├─ functions/ deno.json · _shared/ (+rate-limit.ts) · 11 دالة
│  └─ tests/0000…0043_*.sql         # 44 ملف pgTAP · 219 توكيداً
├─ contracts-vendor/                # 28 وحدة (56 ملفاً) + manifest.json
├─ scripts/ sync-contracts · check-contracts-vendor · generate-seed
│           generate-layer1-enums · generate-layer1-part2
└─ .github/workflows/db-tests.yml
```

---

## 4) الوظائف المكتملة

| # | الوظيفة | الجزء |
|---|---|---|
| 1–19 | أساس الطبقة 0 | AD09.1–3 |
| 20–38 | الطبقة 1 (43 جدولاً · مناظير · Storage · Realtime · 7 RPCs · HMAC · أرشفة · replay) | P18a.1–3 |
| 39 | `0050` نقل فلتر الأرشفة | عابر (P18b) |
| **40** | **`0051` حد المعدل: جدول + RPC · خدمي فقط · غير منشور · fail-closed · نافذتان ذاتياً** | **P19.1** |
| **41** | **سياسة كلمة المرور خادمياً + `secure_password_change`** | **P19.1** |
| **42** | **اختبارات سلبية مولَّدة (5 فاعلين × 45 جدولاً) + منع كتابة الحالة + Storage** | **P19.1** |
| **43** | **`0041` يسدّ #145: دلالة `0050` بنصفيها** | **P19.1** |
| **44** | **`0042` فحص PII على المناظير · `0043` حد المعدل** | **P19.1** |
| **45** | **`validate-upload` بطبقتين + إصلاح اسم الكائن** | **P19.1/3** |

---

## 5) غير المكتملة

- **صف هذا المستودع التالي: AD25** (الطبقة 2 + RLS/Edge النهائي). **P20 في الموبايل** هو صف التشابك التالي.
- **`submit-application` وبقية الدوال لم تُستدعَ HTTPياً** — `validate-upload` وحدها استُدعيت.
- **لا مشروع سحابي** ⇒ لا `link`/`db push`/`secrets set`/جدولة.
- **الطبقة 2 غير مبنية** — لا جداول إدارة ولا مصدر علاقات COI.
- **قرارات بشرية معلّقة** — مدة الدعوة وحدها محسومة.

---

## 6) الخدمات المتصلة

> **لا شيء متصل.** `.env.example` عام فقط. **الأسرار في Edge/GitHub Secrets حصراً** · مخرجات `start` محجوبة/مُفلترة.

## 7) الخدمات التجريبية

> **البذر كتالوجي فقط** (12 دوراً · 152 صلاحية · 528 ربطاً · 5 قواعد SoD) · **صفر صف مستخدم** · حارس fail-closed · `locations` بلا بذر · المناظير تفرض `real`.
> **`edge_rate_limits` بنية عابرة لا سجلات مستخدم** — مفتاح `<function>:<actor uuid>` بلا IP/بريد/حمولة، والـRPC يُبقي نافذتين ⇒ **لا يقع تحت `#7`**.

---

## 8) المشكلات المعروفة

| # | المشكلة | الحالة | ملاحظات |
|---|---|---|---|
| B1–B8 | أساس/تهيئة/API/أنواع | **Closed** | — |
| B3 | لا مشروع سحابي | **Accepted** | AD26/AD31 |
| B4 | قرارات بشرية (JIT · خمول · احتفاظ · نصاب · أدوار · تصدير) | Open | مدة الدعوة محسومة |
| B9 | ازدواج vendor (28 وحدة) | **Accepted** | checksum |
| B10 | لا FORCE RLS | **Accepted** | البديل `42P17` |
| B11 | الطبقة 2 | Open | AD25 |
| B12 | الدوال لم تُستدعَ HTTPياً | **Open جزئياً** | **`validate-upload` استُدعيت (P19.3)** · الباقي لا |
| B13 | لا ذرّية Auth↔DB | Open | تعويض `deleteUser` |
| B14 | COI ذو العلاقة | Open | AD25 |
| B15–B17 | عمر تبعية Deno · TAP داخل DO · `build/` | **Closed/Accepted** | — |
| B18 | ثلاثة مسارات كتابة بلا دالة | Open | لم تُضعف المنح |
| B19 | `notifications.create` | **Closed (P18b.1)** | INSERT ممنوح للمالك |
| B20–B21 | مفاتيح حدود الوظائف · حدود السيرة | Open | fail-closed |
| B22 | إبطال جلسات Auth | Open | `admin.signOut` موجود نصّاً · **إبطال `updateUser` لغيرها غير متحقق** |
| B23–B24 | `locations` · نافذة الاحتفاظ | Open | #29 · AD27 |
| B25–B26 | استثناء المناظير · 12 محجوباً | **Accepted** | — |
| B27 | حدود التخزين مكتوبة لا مولَّدة | Open | تحديث بمهاجرة عند تغيّر `RULES_V1` |
| B28 | إخفاء المؤرشف خرج من RLS | **Accepted (معلن)** | **مُختبَر الآن بـ`0041`** |
| B29 | `0050` بلا اختبار | **Closed (P19.1)** | `0041` (7) |
| B30 | مسارات مرفوضة في المهايئات | Open | 13 مساراً |
| **B31** | **`require_current_password` معطّل** | Open | المهايئ لا يمرّرها ⇒ يحتاج تعديل مهايئ |
| **B32** | **نافذة JWT ساعة بعد الإبطال** | **Accepted (معلن)** | `jwt_expiry=3600` |
| **B33** | **قفل الحساب** | **Accepted (ق-2)** | حد المعدل **لكل IP** |

---

## 9) الخطوة التالية

- **صف التشابك التالي: P21 في \`azib-mobile\` (P20 لم يمسّ backend).** وصف هذا المستودع: **AD25**.
**المطلوب لبدء AD25:** بوابة P19 (\`gate-G8\` موضوعة جزئية) + بوابة P20 (\`gate-G9\` مقترحة) + إشارة المالك.

**🔴 دروس P19:** **psql لا يُبدّل `:'var'` داخل `$$…$$`** ⇒ جدول مؤقت · **الجداول المؤقتة تحتاج منحاً تحت دور مُبدَّل** · **anon لا يملك USAGE على `tests`** ⇒ `set_config` · **`available` قابل للتصفح عمداً فليس IDOR** · **اسم الكائن يشمل البادئة** · **حد الحاوية يسبق الدالة** · **الوسم يشمل المهاجرات والتهيئة وكود الدالة** · **المقيس يحكم لا «التصحيح الذاتي»**.
