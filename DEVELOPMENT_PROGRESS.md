# DEVELOPMENT_PROGRESS — حالة azib-backend

> الحالات: `Not Started` / `In Progress` / `Blocked` / `Done`.
> **Done** = تنفيذ + تحقق فعلي في CI + تحديث وثائق + تقرير صادق.
> **مستودع عام:** لا أسرار ولا بيانات حقيقية.

---

## جدول الأجزاء والمراحل المتشابكة

| # | المرحلة | الحالة | تاريخ | ملاحظات |
|---|---|---|---|---|
| AD09.1 | Governance + Schema Design + Setup Guide | **Done (وثائق)** | 2026-12-09 | 7 ملفات · 9 ADRs · ERD بـ13 جدولاً. |
| AD09.2 | Config · Migrations · Seed · CI | **Done** | 2026-12-17 | `config.jsonc` · 13 مهاجرة · حارس fail-closed مُثبت سلبياً. |
| AD09.3 | Vendor · Edge · pgTAP · Types artifact | **Done** | 2026-12-17 | 16 مهاجرة · **15/53** · 3 دوال · vendor 10 وحدات. |
| **G6** | بوابة AD09 | **مغلقة** | 2026-12-17 | الوسم `gate-G6` على الالتزام. |
| **P18a.1** | خريطة الإسقاط + assistance/finance/profile | **Done** | 2026-12-17 | **26 مهاجرة · 23/90 · 24 جدولاً** · 11 جدول طبقة 1 · **#125 مُغلق**. |
| **P18a.2** | الـ32 المتبقية + مناظير + Storage + Realtime | **Done** | 2026-12-17 | **43 مهاجرة · 32/146 · 56 جدولاً** · 43 جدول طبقة 1. |
| **P18a.3** | 8 دوال Edge + 7 RPCs + vendor بالإغلاق | **Done** | 2026-12-17 | **49 مهاجرة · 38/175 · 57 جدولاً · 11 دالة**. |
| **G7a** | بوابة P18a | **مُحقَّقة بالأدلة** | — | **الوسم `gate-G7a` يضعه المالك بعد دمج هذا التوثيق**. |
| **P18b** (azib-mobile) | Adapters + حاضنة العقود | Not Started | — | **الصف التالي** · بعد `gate-G7a`. |
| AD25 | الطبقة 2 + RLS/Edge النهائي | Not Started | — | جداول الإدارة · runtime · مصدر علاقات COI. |
| AD26 · AD31 | Connect · Deployment | Not Started | — | **إنشاء المشروع السحابي هنا**. |
| AD27 | Security | Not Started | — | يحجبه قرار الاحتفاظ. |

---

## قائمة تحقق P18a.1

- [x] **خريطة إسقاط كاملة (34 عقداً) في رأس الرد واعتُمدت قبل الرفع** ⇒ **43 جدولاً لا 50**.
- [x] **تقسيمات مرفوضة بتبرير مكتوب:** `donation_intents/verified_donations` · `profiles_public/private` · `application_appeals` · `handovers` · `item_photos` · `task_reports` · `wedding_expenses` · `user_preferences/notification_prefs`.
- [x] `0017` **enums مولَّدة (10)** + `0018` **محلية معلَنة (5)**.
- [x] `0019`–`0021` **11 جدولاً**: locations/profiles/user_roles/consents · assistance_programs/applications/documents/eligibility_assessments/dedup_fingerprints · donations/disbursements.
- [x] **المبالغ `bigint` بسقف `9007199254740991`** (أقصى عدد صحيح آمن في JS).
- [x] `0022` **RLS مالك بلا aal2** · `0023` **revoke ثم منح عمودية**.
- [x] `0024` **محور الصرف مشتق ذرّياً** من كل الصفوف بقاعدة الأقل تقدّماً الحيّ ⇒ **#125 مُغلق**.
- [x] `0025` حارس كتابة التبرع · `0026` Realtime لـ9 جداول غير سرية.
- [x] `maker_id ≠ checker_id` CHECK · إثبات إلزامي عند `paid_recorded/confirmed`.
- [x] **الإصلاحات:** منح INSERT عمودية بدل المطلقة · إزالة `security definer` من حارس التبرع · سياسات الإدراج تفرض الحالات الافتراضية · الجداول السرية بـ`throws_ok` · عدّاد الطبقة 0 بالأسماء · `build/` في `.gitignore`.

## قائمة تحقق P18a.2

- [x] `0027` **حد الإخفاء مولَّد من `privacy/suppression.ts`** — لا رقم 10 يدوي.
- [x] `0028` **17 enum نطاقياً مولَّداً** + `0029` **24 محلياً معلَناً**.
- [x] `0030`–`0036` **32 جدولاً** · `0037` **10 مساعدات ملكية DEFINER**.
- [x] `0038` RLS · `0039` **منح عمودية لكل الحالات**.
- [x] `0040` **4 مناظير `my_*` (`security_invoker=true`) + 5 عامة (منظور مالك)**.
- [x] `0041` **5 حاويات Storage** (cv وavatars **موجودان**) + 4 سياسات · المسار يبدأ بمعرّف المالك.
- [x] `0042` Realtime لـ23 جدولاً · `0043` **audit/settings للطبقة 1 عبر RPC ومنظور مقيّد**.
- [x] **انحرافان معلنَين عن الخريطة:** `ambassador_tasks` و`wedding_mutes` كيانان مستقلان ⇒ 43 لا 41.
- [x] **الإصلاحات:** إنشاء عرس قبل فحص `my_weddings` · منع إدراج النفس عضواً في أي عرس · عضوية المجموعة في `wedding_shares` · منح Storage صريحة · artifact للمولَّدات.

## قائمة تحقق P18a.3

- [x] **vendor بالإغلاق الانتقالي الفعلي:** `sync-contracts.mjs` يحسب BFS على `.js` **و**`.d.ts` ⇒ **18 مدخلاً ⇒ 28 وحدة (56 ملفاً)**.
- [x] `check-contracts-vendor.mjs` **بلا تعديل** — manifest-driven لا يعتمد عدداً مثبّتاً (معلن).
- [x] `_shared/{app-user,hmac,layer1-contracts,layer1-schemas}.ts` **إضافة فقط**.
- [x] **8 دوال Edge:** submit-application · create-donation-intent · payment-webhook · confirm-disbursement-received · validate-upload · expire-offers · export-user-data · delete-account.
- [x] **7 RPCs ذرّية:** `submit_application` · `create_donation_intent` · `confirm_disbursement_received` · `expire_offers` · `export_my_data` · `request_account_deletion` · `record_webhook_event`.
- [x] **HMAC خادمي** على الهوية/الهاتف/المستند · الخام **عابر لا يُخزَّن ولا يُسجَّل** · Pepper غائب ⇒ **503 صادق**.
- [x] **الرقم المرجعي من تسلسل SQL** (`AZIB-YYYY-NNNNNN`) — ليس `AZIB-DEMO-` ولا إيصالاً رسمياً.
- [x] **`delete-account` أرشفة + إخفاء هوية + إبطال** — لا حذف نهائي · `retentionDays: null`.
- [x] **`webhook_events` + `UNIQUE(provider,event_id)`** ⇒ منع Replay حقيقي مُختبَر · **NotConnected بلا مزوّد**.
- [x] **`deno check` للـ11** · artifacts: `database-types` · `layer1-generated-migrations` · `contracts-vendor`.
- [x] **الإصلاحات الثلاثة:** حذف `Hex64` غير المستخدم · `hasServiceEnv()` بدل `hasServerEnv()` في submit · `0032` `plan(6)⇒plan(7)` مع `throws_ok` للتقييم و`as_superuser` لإثبات الكتابة ⇒ **+1 توكيد مقصود**.

---

## دفتر الأعداد — بالمقيس

| الجزء | ملفات pgTAP | توكيدات | المهاجرات | جداول public | دوال Edge |
|---|---:|---:|---:|---:|---:|
| AD09 (الأساس) | 15 | 53 | 16 | 13 | 3 |
| **P18a.1** | 23 | 90 | 26 | 24 | 3 |
| **P18a.2** | 32 | 146 | 43 | 56 | 3 |
| **P18a.3** | **38** | **175** | **49** | **57** | **11** |

**جداول public = 13 طبقة 0 + 43 طبقة 1 + 1 `webhook_events`.**
**وحدات الـvendor: 18 مدخلاً ⇒ 28 وحدة ⇒ 56 ملفاً** (من `manifest.json` — لا رقم مخترع).
**أساس متشابك لم يُمسّ:** Mobile **345/1980** · contracts **43/329** · Admin **6/25**.

### توزيع التوكيدات (38 ملفاً · 175)

| الملف | توكيدات | | الملف | توكيدات |
|---|---:|---|---|---:|
| `0000_pgtap_setup` | 1 | | `0019_maker_checker` | 3 |
| `0001_rls_enabled` | 2 | | `0020_disbursement_axis` | 5 |
| `0002_grants_matrix` | 4 | | `0021_layer1_realtime` | 2 |
| `0003_aal1_rejected` | 3 | | `0022_layer1_enums` | 10 |
| `0004_enums_match_contracts` | 5 | | `0023_layer1_p2_setup` | 1 |
| `0005_per_role_visibility` | 12 | | `0024_layer1_p2_rls_grants` | 4 |
| `0006_sod_enforced` | 4 | | `0025_layer1_p2_owner_isolation` | 8 |
| `0007_no_self_grant` | 2 | | `0026_layer1_p2_status_guard` | 8 |
| `0008_assignments_readable` | 2 | | `0027_layer1_p2_views` | 6 |
| `0009_audit_immutable` | 3 | | `0028_storage_policies` | 5 |
| `0010_chain_integrity` | 4 | | `0029_layer1_p2_realtime` | 2 |
| `0011_chain_no_fork` | 2 | | `0030_mobile_audit_settings` | 5 |
| `0012_seed_guard` | 3 | | `0031_layer1_p2_enums` | 17 |
| `0013_allowed_write_returns` | 2 | | `0032_submit_application_rpc` | **7** |
| `0014_invitation_ttl_policy` | 4 | | `0033_donation_intent_rpc` | 4 |
| `0015_layer1_setup` | 1 | | `0034_confirm_disbursement_rpc` | 5 |
| `0016_layer1_rls_and_grants` | 3 | | `0035_expire_offers_rpc` | 3 |
| `0017_layer1_owner_isolation` | 7 | | `0036_account_lifecycle_rpc` | 6 |
| `0018_layer1_status_guard` | 6 | | `0037_webhook_replay` | 4 |

**المجاميع مقيسة:** 53 (AD09) + 37 (P18a.1) + 56 (P18a.2) + 29 (P18a.3) = **175** · `Result: PASS`.

---

## الدروس المُلزِمة (تراكمية)

### القاعدة والسياسات
- [ ] **السياسات لا تُلغي المنح** ⇒ revoke ثم منح صريح + **اختبار منح** بجانب اختبار RLS.
- [ ] **المنع بمنح مفقودة ⇒ `throws_ok('42501')`** — `is_empty` آلية خاطئة (الرفض يسبق السياسة).
- [ ] **حارس يعتمد `current_user` يجب ألا يكون `SECURITY DEFINER`** — وإلا عطّل نفسه.
- [ ] **منع كتابة الحالات بمنح عمودية** لا بـGUC قابل للتزوير.
- [ ] **FORCE RLS على جدول تقرأه مساعدة DEFINER ⇒ `42P17`** — يسري على الطبقتين.
- [ ] **مساعدات الملكية DEFINER** تمنع الدورة على العضوية المتقاطعة (عرس/شريك/سوق).
- [ ] **Realtime يحتاج انتماء الجدول للمنشور** وإلا `RealtimeDisabledForConfiguration`.
- [ ] **السريّة لا تُنشر** — نشر جدول لا يُقرأ يبثّ ما منعته المنح.
- [ ] **منح دالة/عمود جديد بمهاجرة جديدة** — لا تعديل لمنفَّذة.

### pgTAP
- [ ] **`FOREACH … IN ARRAY` بمتغيّر مصفوفة** لا `SELECT` مباشر.
- [ ] **نتائج TAP تُهدر داخل `DO`** ⇒ جدول مؤقت + **توكيدات عليا**.
- [ ] **الكتابة المسموحة بـ`returning`** لا `lives_ok`.
- [ ] **إثبات كتابة جدول سري تحت دور يملك المنح** (`as_superuser`) لا تحت `authenticated`.
- [ ] **إنشاءFixture قبل توكيد منظور غير فارغ** (درس `my_weddings`).
- [ ] **CI يبذر قبل pgTAP** ⇒ اختبار الحارس يفحص مدخلات القرار.

### البيئة والعمليات
- [ ] **الإغلاق الانتقالي على `.js` و`.d.ts` معاً** — وإلا فقد `deno check` نوعاً.
- [ ] **`hasServiceEnv()` قبل أي `serviceClient()`** — الغياب رفض صادق لا فشل غامض.
- [ ] **لا تصدير نوعي لقيمة غير مستخدمة** (`Hex64`) — قد يُسقط `deno check`.
- [ ] **CLI 3.6.0 يولّد `config.jsonc`** · إشعار إصدار أحدث **ليس** أمر ترقية.
- [ ] **لا تعطيل ضابط سلسلة توريد** (npm `allow-git` / Deno dependency age).
- [ ] **مخرجات `supabase start` تحوي مفاتيح** ⇒ حجب/فلترة.
- [ ] **دفتر الأعداد من المقيس** · **أي انحراف عن خريطة معتمدة يُعلن في نفس الرد**.
- [ ] **مسار كتابة حسّاس بلا دالة ⇒ بند مفتوح**، لا فتح المنح لتحصيل الأخضر.

---

## البنود المفتوحة (في PROJECT_CONTEXT §8)

- [ ] **B12** الدوال الـ11 لم تُستدعَ HTTPياً ⇒ AD25/AD26.
- [ ] **B18** ثلاثة مسارات كتابة بلا دالة (اعتراض/سحب/`updateStatus`).
- [ ] **B19** `notifications.create` خدمي فقط ⇒ يمسّ Contract Tests في P18b.
- [ ] **B20/B21** مفاتيح حدود الوظائف غير مرسلة · حدود السيرة مستعارة.
- [ ] **B22** إبطال جلسات Auth غير منفَّذ · **B13** لا ذرّية Auth↔DB · **B14** COI ذو العلاقة.
- [ ] **B23** `locations` بلا بذر · **B24** نافذة الاحتفاظ معلّقة.
- [ ] **B3** لا مشروع سحابي · **B11** الطبقة 2 · **B4** قرارات بشرية.
- [ ] **B9/B10/B15/B25/B26** ازدواج vendor · غياب FORCE · عمر تبعية Deno · استثناء المناظير · حجب Realtime — **مقبولة معلَنة**.

---

## بوابات التشابك

| البوابة | الشرط | الحالة |
|---|---|---|
| G1 · G2 · G5 | azib-mobile (M2 · P17 Lite · M2b) | **مغلقة** |
| G3 | Admin AD01+AD02 | **مغلقة** |
| G4 | AD03 + وسم `v0.1.0` | **مغلقة** (`72ba151…`) |
| G6 | AD09.1+2+3 بأدلة CI | **مغلقة** (`gate-G6`) |
| **G7a** | **P18a.1+2+3 بأدلة CI** | **مُحقَّقة بالأدلة** — الوسم `gate-G7a` بعد الدمج |
| **G7b** | **P18b (adapters + حاضنة العقود)** | لم تُغلق — **الصف التالي** |
