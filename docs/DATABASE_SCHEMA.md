# DATABASE_SCHEMA — الطبقتان 0 و1 (AD09 + P18a)

> **مُطابَق للتنفيذ المُنجَز:** **51 مهاجرة (0001–0051)** · **44 ملف pgTAP / 219 توكيداً · PASS**.
> **58 جدولاً** = 13 طبقة 0 + 43 طبقة 1 + `webhook_events` + **`edge_rate_limits`** (§20). 
> **`0050`** نقل فلتر الأرشفة من سياسات SELECT إلى قراءة المُهايئ (§19) — **الأعداد لم تتغيّر**.
> **58 جدولاً في `public`** = **13 طبقة 0** + **43 طبقة 1** + **`webhook_events`** + **`edge_rate_limits`**.
> **الطبقة 1 مملوكة لهذا المستودع (P18a)** ويستهلكها الموبايل في **P18b**. الطبقة 2 لـ**AD25**.
> **§§1–10 = الطبقة 0** · **§§11–18 = الطبقة 1 والبنية التحتية** · **§19 = `0050`** · **§20 = `0051`**. 
> **مستودع عام:** لا أسرار ولا بيانات حقيقية.

---

## 1) السكيمات والامتدادات

| السكيما | الغرض | مكشوفة لـPostgREST |
|---|---|---|
| `public` | **58 جدولاً** + **12 منظراً** (2 للطبقة 0 + 10 للطبقة 1) + **10 RPCs عامة** (1 للطبقة 0 + 9 للطبقة 1) + **`consume_rate_limit` (خدمي فقط)** | **نعم** |
| **`private`** | الطبقة 0: `has_permission` · `has_role` · `audit_chain_assign` · `audit_chain_payload` · `audit_forbid_mutation` · `enforce_*_sod` · `staff_invitation_ttl_days` · `staff_invitations_set_expiry` — الطبقة 1 (**17 إضافة**): `axis_rank` · `recompute_disbursement_axis` · `disbursements_axis_trigger` · `disbursements_guard` · `touch_updated_at` · `donations_client_guard` · `small_number_threshold` · `owns_partner` · `owns_souk_item` · `souk_request_party` · `owns_job` · `wedding_member_role` · `is_wedding_member` · `wedding_can_edit` · `owns_volunteer_profile` · `owns_ambassador` · `owns_audit_target` | **لا — ممنوع كشفها** |
| `storage` | 5 حاويات + 4 سياسات على `storage.objects` (§16) | حسب الافتراضي |
| `extensions` | `pgcrypto` · `pg_trgm` · `unaccent` (+`pgtap` في الاختبارات فقط) | لا |
| **`tests`** | حاضنة pgTAP: helpers + منح USAGE/EXECUTE | لا |
| `auth` | يديرها GoTrue | حسب الافتراضي |

**`0001`:** `create extension if not exists … with schema extensions` للثلاثة · `create schema private` · `revoke all on schema private from public` · `grant usage` لـ`authenticated/service_role`.
**`pgtap` لا يُنشأ في مهاجرة إنتاج** — يُنشئه `0000_pgtap_setup.sql`.

---

## 2) ERD

```mermaid
erDiagram
  staff_profiles ||--o{ staff_role_assignments : "holds"
  roles          ||--o{ staff_role_assignments : "granted as"
  roles          ||--o{ role_permissions       : "bundles"
  permissions    ||--o{ role_permissions       : "included in"
  staff_profiles ||--o{ access_grants          : "requests JIT"
  permissions    ||--o{ access_grants          : "elevates to"
  staff_profiles ||--o{ staff_invitations      : "invited by"
  roles          ||--o{ staff_invitations      : "offered role"
  staff_profiles ||--o{ login_events           : "signs in"
  staff_profiles ||--o{ audit_logs             : "acts"
  policy_versions ||--o{ system_settings       : "active version"

  staff_profiles {
    uuid id PK
    uuid user_id UK
    text display_name
    staff_status status
    bool mfa_required
    data_origin data_origin
    timestamptz created_at
    timestamptz updated_at
  }
  roles {
    text id PK
    text label_key
    bool is_privileged
    bool is_executive
  }
  permissions {
    text id PK
    module_key module
    text resource
    text action
    bool is_sensitive
    text label_key
  }
  role_permissions {
    text role_id PK
    text permission_id PK
  }
  staff_role_assignments {
    uuid id PK
    uuid staff_id FK
    text role_id FK
    text_arr regions
    timestamptz starts_at
    timestamptz ends_at
    timestamptz revoked_at
    uuid revoked_by FK
    uuid granted_by FK
    uuid second_approver_id FK
    text reason_key
    timestamptz created_at
  }
  access_grants {
    uuid id PK
    uuid staff_id FK
    text permission_id FK
    access_grant_status status
    text reason_key
    timestamptz requested_at
    timestamptz starts_at
    timestamptz expires_at
    timestamptz revoked_at
    uuid approved_by FK
    timestamptz created_at
  }
  sod_rules {
    text id PK
    sod_rule_kind kind
    sod_action_arr actions
    text code
    bool allow_override
  }
  staff_invitations {
    uuid id PK
    text email
    uuid invited_by FK
    text role_id FK
    text_arr regions
    invitation_status status
    text token_hash
    timestamptz expires_at
    timestamptz accepted_at
    timestamptz revoked_at
    timestamptz created_at
  }
  login_events {
    uuid id PK
    uuid staff_id FK
    login_event_outcome outcome
    text aal
    text ip_hash
    text user_agent_hash
    timestamptz occurred_at
    data_origin data_origin
  }
  audit_logs {
    bigint seq PK
    uuid id UK
    uuid actor_id
    text actor_kind
    text action
    text target
    jsonb meta
    data_origin data_origin
    timestamptz created_at
    text prev_hash UK
    text row_hash UK
  }
  audit_anchors {
    uuid id PK
    bigint seq UK
    text row_hash
    timestamptz anchored_at
    uuid anchored_by FK
    text note_key
  }
  system_settings {
    text key PK
    jsonb value
    uuid active_policy_version_id FK
    uuid updated_by FK
    timestamptz updated_at
  }
  policy_versions {
    uuid id PK
    text key
    int version
    policy_version_status status
    jsonb value
    uuid published_by FK
    timestamptz published_at
    timestamptz created_at
  }
```

> `audit_anchors.seq` **بلا مفتاح أجنبي** إلى `audit_logs` — مرساة مستقلة تُثبت رأس السلسلة ولا تُقيّد الإلحاق.

---

## 3) Enums (`0002` مولَّدة · `0003` محلية)

### 3.1 مولّدة من contracts — يقارنها `0004_enums_match_contracts` حرفياً

| النوع | العدد | المصدر في الـvendor |
|---|---|---|
| `admin_role` | **12** | `permissions/roles.js → ADMIN_ROLES` |
| `module_key` | **17** | `permissions/catalog.js → MODULE_KEYS` |
| `sod_action` | **4** | `sod/rules.js → SOD_ACTIONS` |
| `sod_rule_kind` | **5** | مشتق من `SOD_RULES[].kind` (distinct مرتّب) |
| `data_origin` | **2** | `schemas/common.js → DataOriginSchema.options` |

**لا قيمة تُكتب يدوياً.** المولّد يُخرج `create type … as enum (…)`، والمولّد **يرفض الكتابة فوق `0002` قائم** ويكشف الانحراف.

### 3.2 محلية معلَنة (بنيوية لا سياسة)

| النوع | القيم |
|---|---|
| `staff_status` | `invited` · `active` · `suspended` · `disabled` |
| `invitation_status` | `pending` · `accepted` · `expired` · `revoked` |
| `access_grant_status` | `requested` · `active` · `expired` · `revoked` |
| `policy_version_status` | `draft` · `published` · `superseded` |
| `login_event_outcome` | `success` · `failure` |

**لا مدة ولا نصاب ولا عتبة في أي نوع.** الاستثناء الوحيد المحسوم: **مدة الدعوة 7 أيام** — وهي **في السياسة لا في النوع** (§9).

---

## 4) الجداول — قيود جوهرية (`0004`–`0006`)

| الجدول | قيود |
|---|---|
| `staff_profiles` | `user_id` **UNIQUE** → `auth.users(id)` · **لا INSERT/UPDATE لـ`authenticated`** (الإنشاء بدعوة Edge فقط) |
| `roles` / `permissions` / `role_permissions` | بذرة مولّدة · PK مركّب للربط · **لا كتابة لـ`authenticated`** |
| `staff_role_assignments` | `ends_at > starts_at` · `revoked_at ⇒ revoked_by` · **trigger قاعدة الشخصين** · **trigger منع منح النفس** · **trigger حصرية Auditor** |
| `access_grants` | `expires_at > starts_at` · **لا default رقمي للمدة** · `reason_key` إلزامي · trigger يفرض `approved_by ≠ staff_id` ونافذة زمنية عند `active` |
| `sod_rules` | **`check (allow_override = false)`** — لا مسار تجاوز حتى لـ`super_admin` |
| `staff_invitations` | **`token_hash` فقط** · فهرس فريد جزئي على `email where status='pending'` · **`expires_at` يضبطه trigger السياسة** |
| `login_events` | **`ip_hash`/`user_agent_hash` فقط** — لا IP ولا UA خام |
| `audit_logs` / `audit_anchors` | §8 · **إلحاق فقط** |
| `system_settings` | `key` PK · صف `environment` **لا تُنشئه مهاجرة** · صف `staff_invitation` من `0014` |
| `policy_versions` | `UNIQUE(key, version)` · `version > 0` |

**النطاق الجغرافي:** `regions text[]` — **فارغة ⇒ نطاق عام**، غير فارغة ⇒ قصر. تُفحص داخل `private.has_permission`.

---

## 5) الدوال

### 5.1 `private` — SECURITY DEFINER · `SET search_path = ''` · أسماء مؤهّلة

| الدالة | المهاجرة | الغرض |
|---|---|---|
| `has_permission(text, text)` | 0007 | aal2 + تعيين ساري (زمن/نطاق) + JIT ساري |
| `has_role(text)` | 0007 | aal2 + تعيين ساري |
| `audit_chain_assign()` | 0011 · **استُبدلت في 0015** | قفل استشاري + `prev_hash` + `row_hash` |
| **`audit_chain_payload(audit_logs)`** | **0015** | **التطبيع الوحيد** — يستدعيه الكاتب والمتحقق |
| `audit_forbid_mutation()` | 0011 | يرفع استثناءً على UPDATE/DELETE/TRUNCATE |
| `enforce_role_assignment_sod()` | 0012 | شخصان · منع منح النفس · حصرية Auditor |
| `enforce_access_grant_sod()` | 0012 | سبب إلزامي · `approved_by ≠ staff_id` · نافذة |
| **`staff_invitation_ttl_days()`** | **0014** | يقرأ السياسة · **fail-closed** |
| **`staff_invitations_set_expiry()`** | **0014** | يضبط `expires_at` متجاوزاً قيمة العميل |

**كل دالة:** `revoke all … from public` ثم منح صريح. **`0016`** يمنح EXECUTE على `audit_chain_payload` لـ`authenticated/service_role` (**بمهاجرة جديدة — ADR-0013**).

### 5.2 `public`

| الكائن | المهاجرة | الخصائص |
|---|---|---|
| `my_role_assignments` | 0013 | **`security_invoker = true`** · صفوف المستدعي فقط |
| `my_permissions` | 0013 | **`security_invoker = true`** · `(permission_id, regions)` للتعيينات السارية |
| **`verify_audit_chain()`** | **0015** | **`security invoker`** + فحص `audit.integrity.verify` داخلياً ⇒ يعيد `{ ok, length, headHash, brokenAtSeq }` |

---

## 6) مصفوفة السياسات (`0008` + `0009`)

**كل جدول:** `enable row level security`. **`staff_role_assignments`: ENABLE بلا FORCE** (ADR-0006).
**`0008`** ينشئ سياسة **`aal2_required` `AS RESTRICTIVE`** على **الـ13** عبر متغيّر `tables text[]`.

| الجدول | RESTRICTIVE aal2 | قراءة | كتابة |
|---|---|---|---|
| `staff_profiles` | ✅ | صفّ المستخدم + `users.profile.read` | **لا شيء** |
| `roles` · `permissions` · `role_permissions` · `sod_rules` | ✅ | `using (true)` | لا شيء |
| `staff_role_assignments` | ✅ | **صفوفي (بلا الدالة)** + `rbac.role.read` | `rbac.role.assign` (insert/update) |
| `access_grants` | ✅ | صفوفي + `rbac.grant.read` | طلب ذاتي (`status='requested'`) · اعتماد `rbac.role.assign` |
| `staff_invitations` | ✅ | `auth.account.read` | `auth.account.update` |
| `login_events` | ✅ | صفوفي + `auth.session.read` | لا شيء |
| `audit_logs` | ✅ | `audit.entry.read` | **INSERT فقط** (`audit.entry.append`) |
| `audit_anchors` | ✅ | `audit.entry.read` | INSERT (`audit.integrity.verify`) |
| `system_settings` | ✅ | `settings.config.read` | `settings.config.update` |
| `policy_versions` | ✅ | `settings.policy.read` | `settings.policy.publish` |

**`anon`: لا سياسة ولا منح.**

```
create policy aal2_required on public.<table>
  as restrictive for all to authenticated
  using ((select auth.jwt() ->> 'aal') = 'aal2')
  with check ((select auth.jwt() ->> 'aal') = 'aal2');
```

---

## 7) مصفوفة المنح (`0010` + `0016`)

**البداية:** `revoke all on all tables in schema public from anon, authenticated;` (+ sequences + functions).

| الجدول | `authenticated` | `service_role` |
|---|---|---|
| `staff_profiles` | **SELECT فقط** | ALL |
| `roles` · `permissions` · `role_permissions` · `sod_rules` | SELECT | ALL |
| `staff_role_assignments` · `access_grants` | SELECT · INSERT · UPDATE | ALL |
| `staff_invitations` | SELECT · UPDATE | ALL |
| `login_events` | SELECT | ALL |
| **`audit_logs` · `audit_anchors`** | **SELECT · INSERT فقط** | **SELECT · INSERT فقط** |
| `system_settings` | SELECT · UPDATE | ALL |
| `policy_versions` | SELECT · INSERT · UPDATE | ALL |

**`revoke UPDATE, DELETE, TRUNCATE on audit_logs, audit_anchors from public, anon, authenticated, service_role;`**
**`0016`:** `grant execute on function private.audit_chain_payload(public.audit_logs) to authenticated, service_role;`

---

## 8) سلسلة هاش التدقيق (`0011` + `0015`)

**التكوين:** أول صف `prev_hash = repeat('0', 64)`.

**BEFORE INSERT:**
1. `perform pg_advisory_xact_lock(hashtext('public.audit_logs.chain')::bigint);`
2. آخر `row_hash` بـ**`order by seq desc limit 1`** (لا `r.seq` — غامض داخل حلقة).
3. `canonical = private.audit_chain_payload(NEW)` — **`jsonb_build_object` يرتّب المفاتيح حتمياً**.
4. `row_hash = encode(extensions.digest(prev_hash || canonical, 'sha256'), 'hex')`.

**الحمولة:** `id · actor_id · actor_kind · action · target · meta · data_origin · created_at`.

**منع التعديل:** REVOKE + trigger BEFORE UPDATE/DELETE (لكل صف) وTRUNCATE (لكل عبارة) على الجدولين.

**التحقق:** `public.verify_audit_chain()` يعيد الحساب من التكوين ويقارن `prev_hash` بالسلسلة و`row_hash` بالمُعاد حسابه ⇒ أول انحراف في `brokenAtSeq`.

---

## 9) حارس البذر ومدة الدعوة (`seed.sql` + `0014`)

**الحارس (قبل أي إدراج):** صف `environment` مفقود أو `value is null` ⇒ `raise exception 'seed refused: …'` · `is_production ≠ false` ⇒ رفض · `allow_seed ≠ true` ⇒ رفض · كل إدراج **idempotent**.

**البذر كتالوجي:** **12 دوراً · 152 صلاحية · 528 ربطاً · 5 قواعد SoD** · **صفر صف مستخدم**.

**مدة الدعوة (ADR-0010):** `policy_versions('staff_invitation', v1, published, {"ttlDays":7})` + `system_settings` بمؤشّر النسخة + `staff_invitation_ttl_days()` **fail-closed** + trigger يضبط `expires_at` ⇒ **7 أيام**، وتغيير السياسة يغيّرها **بلا نشر كود**.

---

## 10) فهارس الطبقة 0 وخريطة اختبارات AD09 (15 ملفاً · 53 توكيداً)
> الخريطة الكاملة للطبقتين (**38 ملفاً · 175 توكيداً**) في **§18**.

**فهارس:** `staff_role_assignments(staff_id, role_id)` + فهرس جزئي للساري · `access_grants(staff_id, status)` · `audit_logs(seq desc)` · `login_events(staff_id, occurred_at desc)` · فهرس فريد جزئي على `staff_invitations(email) where pending` · `pg_trgm` على `staff_profiles.display_name` · `unaccent` للبحث الإداري.

| الملف | توكيدات | يقيس |
|---|---|---|
| `0000_pgtap_setup` | 1 | امتداد + سكيما `tests` + helpers + **منح USAGE/EXECUTE** |
| `0001_rls_enabled` | 2 | **صفر جدول بلا RLS** · **13 جدولاً** |
| `0002_grants_matrix` | 4 | anon صفر · لا تعديل تدقيق · `staff_profiles` SELECT فقط |
| `0003_aal1_rejected` | 3 | aal1 مرفوض · aal2 مقبول (**التقاط المعرّف قبل التبديل**) |
| `0004_enums_match_contracts` | 5 | `enum_range` = مصفوفات contracts |
| `0005_per_role_visibility` | 12 | RLS يوافق الكتالوج لكل دور (**جدول مؤقت + توكيدات عليا**) |
| `0006_sod_enforced` | 4 | شخصان · حصرية Auditor · لا تجاوز لـsuper_admin |
| `0007_no_self_grant` | 2 | منع منح النفس |
| `0008_assignments_readable` | 2 | **لا `42P17`** · منظور `my_role_assignments` |
| `0009_audit_immutable` | 3 | UPDATE/DELETE/TRUNCATE مرفوضة |
| `0010_chain_integrity` | 4 | 64 صفراً · سلسلة سليمة · `verify_audit_chain` (**تحت aal2 قبل `as_superuser`**) |
| `0011_chain_no_fork` | 2 | لا تفرّع تحت دفعة إدراجات |
| `0012_seed_guard` | 3 | **مدخلات قرار الحارس** (CI يبذر قبل pgTAP) |
| `0013_allowed_write_returns` | 2 | كتابة مسموحة بـ**`RETURNING`** |
| `0014_invitation_ttl_policy` | 4 | **7 أيام + تغيير السياسة ⇒ 14** |
| **المقيس** | **53** | **`Result: PASS`** |

**التبديل:** `tests.as_staff(user_id, aal)` يضبط `role` + **`request.jwt.claims`** (JSON كامل) + `request.jwt.claim.sub` · `tests.as_superuser()` يعيد `postgres`.
**الحاضنة:** `tests.make_staff` · `tests.user_of` · `tests.bootstrap_admin` (ثلاثة موظفين لتحقيق قاعدة الشخصين) · `tests.grant_role`.

---

## 11) الطبقة 1 — جرد الجداول (43) + البنية التحتية (1)

**المهاجرات:** `0017`–`0026` (P18a.1) · `0027`–`0043` (P18a.2) · `0044`–`0049` (P18a.3).
**القاعدة:** **جدول واحد لكل كيان** (ADR-0014). كل جدول: `data_origin` + `created_at`، و`updated_at`/`deleted_at` حيث يلزم.

| النطاق | المهاجرة | الجداول | العدد |
|---|---|---|---:|
| الملف/الهوية | `0019` | `locations` · `profiles` · `user_roles` · `consents` | 4 |
| المساعدات | `0020` | `assistance_programs` · `assistance_applications` · `application_documents` · `eligibility_assessments` · `dedup_fingerprints` | 5 |
| التمويل | `0021` | `donations` · `disbursements` | 2 |
| التفاعل/المحتوى | `0030` | `notifications` · `content_articles` · `charter_pledges` · `saved_items` · `reports` | 5 |
| الشركاء | `0031` | `partner_businesses` · `partner_verifications` · `partner_offers` · `ambassadors` · `ambassador_tasks` | 5 |
| سوق الخير | `0032` | `donated_items` · `item_requests` · `souk_messages` | 3 |
| الوظائف/التطوع | `0033` | `job_opportunities` · `job_applications` · `volunteer_profiles` · `volunteer_tasks` | 4 |
| الأعراس | `0034` | `group_weddings` · `wedding_participants` · `wedding_join_requests` · `wedding_invitations` · `wedding_polls` · `wedding_votes` | 6 |
| ميزانية الأعراس | `0035` | `wedding_budgets` · `wedding_budget_items` · `wedding_shares` · `wedding_agreements` · `wedding_service_requests` · `wedding_messages` · `wedding_mutes` | 7 |
| الأدوات | `0036` | `budget_plans` · `checklists` | 2 |
| **مجموع الطبقة 1** | | | **43** |
| بنية تحتية | `0049` | `webhook_events` | 1 |

**انقسامان مبرَّران (ADR-0014):** `eligibility_assessments` (**`scoreVisibility:'hidden'`** — JSONB على الطلب لقرأه مالكه) · `application_documents` (**استعلام بالبصمة** لمكافحة التكرار).
**تقسيمات مرفوضة:** التبرع/الملف/الاعتراض/التسليم/الصور/تقرير الميزة/مصروفات العرس/التفضيلات.
**`locations` بلا بذر** (#29) · **`saved_items`/`reports` متعددة الأشكال** (`kind` + `ref_id`/`target_id`).

---

## 12) ERD الطبقة 1 (علاقات فقط — 43 جدولاً + البنية التحتية)

> كل جدول مالك يرتبط بـ`auth.users(id)` بـ`on delete restrict`. **حواف `auth.users` محذوفة من الرسم للوضوح** — الاقتصار على العلاقات داخل الطبقة.

```mermaid
erDiagram
  locations            ||--o{ locations            : "parent"
  locations            ||--o{ profiles             : "city (deepest id)"
  assistance_programs  ||--o{ assistance_applications : "program"
  assistance_programs  ||--o{ donations            : "program"
  assistance_applications ||--o{ application_documents : "documents"
  assistance_applications ||--|| eligibility_assessments : "advisory (hidden)"
  assistance_applications ||--o{ disbursements     : "disbursements"
  partner_businesses   ||--o{ partner_verifications : "verification history"
  partner_businesses   ||--o{ partner_offers       : "offers"
  partner_businesses   ||--o{ job_opportunities    : "publisher (optional)"
  partner_businesses   ||--o{ wedding_service_requests : "service target"
  ambassadors          ||--o{ ambassador_tasks     : "tasks"
  donated_items        ||--o{ item_requests        : "requests"
  item_requests        ||--o{ souk_messages        : "coordination"
  job_opportunities    ||--o{ job_applications     : "applications"
  volunteer_profiles   ||--o{ volunteer_tasks      : "tasks"
  group_weddings       ||--o{ wedding_participants : "members"
  group_weddings       ||--o{ wedding_join_requests : "join requests"
  group_weddings       ||--o{ wedding_invitations  : "invitations"
  group_weddings       ||--o{ wedding_polls        : "polls"
  group_weddings       ||--o{ wedding_budgets      : "versions"
  group_weddings       ||--o{ wedding_budget_items : "items (denormalised group)"
  group_weddings       ||--o{ wedding_agreements   : "agreements"
  group_weddings       ||--o{ wedding_service_requests : "service requests"
  group_weddings       ||--o{ wedding_messages     : "chat"
  group_weddings       ||--o{ wedding_mutes        : "mutes"
  wedding_polls        ||--o{ wedding_votes        : "one vote per user"
  wedding_budgets      ||--o{ wedding_budget_items : "items"
  wedding_budgets      ||--o{ wedding_shares       : "approvals"
  wedding_budgets      ||--o{ wedding_agreements   : "adopted version"
```

**جداول بلا حواف داخل الطبقة (مرتبطة بـ`auth.users` فقط أو مستقلة):** `user_roles` · `consents` · `dedup_fingerprints` (`subject_id` بلا FK) · `notifications` · `content_articles` · `charter_pledges` · `saved_items` · `reports` · `budget_plans` · `checklists` · **`webhook_events`** (مستقلة تماماً).

---

## 13) Enums الطبقة 1 (32 مولَّدة إجمالاً · 34 محلية إجمالاً)

| المهاجرة | العدد | النوع | الأمثلة |
|---|---:|---|---|
| `0017` | 10 | **مولَّدة** | `application_status`(11) · `appeal_status`(3) · **`disbursement_axis_status`(5)** · **`finance_disbursement_status`(7)** · `donation_status`(8) · `program_status`(4) · `program_kind`(5) · `profile_gender`(3) · `marital_status`(5) · `application_document_kind`(4) |
| `0018` | 5 | محلية معلَنة | `app_role`(7 · **أدوار التطبيق فقط**) · `location_level`(3) · `consent_kind`(5) · `fingerprint_kind`(3) · `appeal_record_status`(2) |
| `0028` | 17 | **مولَّدة** | `partner_status` · `offer_status` · `offer_discount_type` · `offer_audience` · `souk_status` · `souk_condition` · `souk_delivery_method` · `job_status` · `job_work_type` · `job_schedule` · `job_application_method` · `volunteer_status` · `volunteer_help_type` · `wedding_status` · `notification_priority` · `plan_category` · `checklist_item_state` |
| `0029` | 24 | محلية معلَنة | `report_status` · `report_target_kind` · `saved_item_kind` · `ambassador_*` · `partner_verification_status` · `souk_request_status` · `chat_message_status` · `job_application_status` · `volunteer_task_*` · `wedding_group_role` · `wedding_member_status` · `wedding_join_request_status` · **`group_invitation_status`** · `wedding_poll_*` · `wedding_tie_break_rule` · `wedding_budget_category` · `wedding_split_mode` · `wedding_budget_version_status` · `wedding_budget_scope` · `wedding_service_request_status` |

**🔴 تصادم أسماء مُعالَ (ADR-0014):** **محور الإدارة (5)** على `assistance_applications.disbursement_status` **مشتق خادمياً**، و**اتحاد التمويل (7)** على `disbursements.status`. **نوعان منفصلان لا نوع واحد.**
**`group_invitation_status` ≠ `invitation_status`** (الطبقة 0): الأول فيه `declined`، الثاني فيه `expired`.
**المقارنة الحرفية:** `tests/0022_layer1_enums.sql` (10) · `tests/0031_layer1_p2_enums.sql` (17).

---

## 14) RLS ومنح الطبقة 1 (`0022` · `0023` · `0038` · `0039`)

**كل جدول `ENABLE ROW LEVEL SECURITY` · بلا `FORCE`** (ADR-0006) · **بلا aal2** (ADR-0014).

| النمط | القاعدة |
|---|---|
| **مالك مباشر** | `user_id`/`owner_id`/`applicant_id`/`donor_id`/`reporter_id`/`publisher_id` = `(select auth.uid())` |
| **مالك عبر أب** | `application_documents` · `disbursements` عبر `assistance_applications` · `wedding_*` عبر مساعدة عضوية |
| **عضوية/ملكية بمساعدة DEFINER** | `private.is_wedding_member` · `wedding_can_edit` · `owns_partner` · `owns_souk_item` · `souk_request_party` · `owns_job` · `owns_volunteer_profile` · `owns_ambassador` |
| **تصفّح عام مقيّد** | `donated_items` (`available`) · `job_opportunities` (`open`) · `group_weddings` (`open/planning/agreed`) · `content_articles` (`published_at` غير فارغ) — كلها `deleted_at is null` |
| **مسار موظف** | `private.has_permission(...)` — **يفحص aal2 داخلياً** · لا سياسة موظف بلا صلاحية |
| **رفض افتراضي** | `eligibility_assessments` · `dedup_fingerprints` · `webhook_events`: **بلا سياسة وبلا منح لـ`authenticated`** |

**المنح: revoke أولاً ثم منح صريح · الحالات محمية عمودياً (ADR-0016).**

| الجدول | أعمدة UPDATE المسموحة للعميل | أعمدة محجوبة |
|---|---|---|
| `assistance_applications` | `requested_amount` · `notes` · `payload` · `publication_consent` · `deleted_at` · `updated_at` | **`status` · `appeal_status` · `disbursement_status`** · `reference_number` · `submitted_at` · `reviewer_note` · `decision` · `info_request` · `appeal` |
| `donations` | `status` (**إلغاء النية فقط** بحارس `0025`) · `note` · `deleted_at` · `updated_at` | `verified_at` · `verified_by` · `receipt_number` · `provider_reference` · `amount` · `donor_id` |
| `disbursements` | **لا شيء** (SELECT فقط) | كل شيء — التأكيد عبر RPC |
| `partner_offers` · `donated_items` · `job_opportunities` · `volunteer_tasks` · `group_weddings` · `item_requests` · `reports` · `wedding_polls` · `wedding_budgets` | أعمدة المالك/المحرّر فقط | **`status`** |
| `profiles` · `consents` · `charter_pledges` · `saved_items` · `budget_plans` · `checklists` · `notifications` | أعمدة المالك (والإبطال/القراءة/الحذف حيث ينطبق) | معرّف المالك · الأصل |

**سياسات الإدراج تفرض الحالة الافتراضية:** الطلب `draft/none/none` · التبرع `intent_created` وحقول التحقق `null` · البلاغ `open` · التحقق `pending` · طلب السوق `pending` · تقديم الوظيفة `submitted` · طلب الانضمام `pending`.
**`anon`: صفر منح على أي جدول أساس** — الوصول العام عبر المناظير فقط (§15).

---

## 15) مناظير الطبقة 1 (10) — صنفان (`0040` · `0043`)
> **وللطبقة 0 منظران سابقان** (`my_role_assignments` · `my_permissions` — `0013`) ⇒ **12 منظراً في `public`**.

| الصنف | المناظير | الخصائص |
|---|---|---|
| **`my_*` (4)** | `my_saves` · `my_reports` · `my_weddings` · `my_volunteer_tasks` | **`security_invoker = true`** · `authenticated` فقط · صفوف المستدعي |
| **`public_*` (6)** | `public_offers` · `public_programs` · `public_articles` · `public_weddings` · `public_impact` · `public_settings` | **منظور مالك — استثناء معلَن (ADR-0015)** · التعريف هو الضابط |

**ضوابط التعريف في المناظير العامة:**
- **إخفاء هوية:** لا `owner_id`/`applicant_id`/`organizer_id` · لا هاتف/اتصال · لا ملاحظات · لا مبلغ فردي.
- **`data_origin = 'real'`** دائماً ⇒ **demo غير مرئي**.
- **حجب الأعداد الصغيرة والمبالغ معها** عبر **`private.small_number_threshold()`** — **مولَّدة من `privacy/suppression.ts` في `0027`**، لا رقم يدوي.
- **`public_offers`** يشترط: العرض `active` + الشريك `verified` + **سجل تحقق `verified` ساري `valid_until`**.
- **`public_weddings`** بدقة **شهر** (`to_char(scheduled_date,'YYYY-MM')`) — لا يوم ولا حلقات.
- **`public_settings`** بمفاتيح بيضاء متحققة فقط (`maxGroupSize` · `statsMinCount` · `soukMaxActiveRequests` · `soukMaxItemImages` · `soukItemExpiryDays` · `soukRequireItemReview`) — **أي مفتاح آخر مُسقَط** · **غير مكشوف لـ`anon`**.

**المنح:** `my_*` لـ`authenticated` · `public_offers/programs/articles/weddings/impact` لـ`anon`+`authenticated` · `public_settings` لـ`authenticated` فقط.

---

## 16) Storage (`0041`) — 5 حاويات · 4 سياسات

| الحاوية | عامة | الحد | MIME |
|---|---|---:|---|
| `application-docs` | لا | 10 MiB | jpeg · png · pdf |
| `partner-verification` | لا | 10 MiB | jpeg · png · pdf |
| `souk-photos` | لا | 5 MiB | jpeg · png |
| **`cv`** | لا | 10 MiB | jpeg · png · pdf |
| **`avatars-public-optional`** | **نعم** | 5 MiB | jpeg · png |

**الحدود مطابقة للقيم المؤكدة في `RULES_V1.documentLimits`** (صور 5MB · PDF 10MB) — لكنها **مكتوبة في `0041` لا مولَّدة**، بخلاف حد الإخفاء المولَّد في `0027`. ⇒ **ترقية وسم العقود لا تحدّثها تلقائياً**؛ تحديثها يحتاج مهاجرة جديدة. **حدود السيرة مستعارة منها (B21)**.
**السياسات:** `azib_owner_upload` · `azib_owner_read` · `azib_owner_delete` تشترط **`split_part(name,'/',1) = auth.uid()::text`** (SQL قياسي — لا اعتماد على مساعدة storage غير متحققة) · `azib_public_avatar_read` للـavatars فقط.
**منح صريحة على `storage.objects` لـ`authenticated`** + USAGE على السكيما.
**`cv` و`avatars` موجودان نصّاً** — الموبايل يرفع سيرة (P13) وصورة (P06). **لا PII في اسم كائن الـavatars.**

---

## 17) Realtime (`0026` · `0042`) — 32 منشوراً / 12 محجوباً

**انتماء الجدول إلى `supabase_realtime` إلزامي** وإلا رفض السيرفر الاشتراك بـ**`RealtimeDisabledForConfiguration`** (نص `.d.ts`).

| المجموعة | العدد | الجداول |
|---|---:|---|
| **منشورة (P18a.1)** | 9 | `locations` · `profiles` · `user_roles` · `consents` · `assistance_programs` · `assistance_applications` · `application_documents` · `donations` · `disbursements` |
| **منشورة (P18a.2)** | 23 | `notifications` · `saved_items` · `partner_offers` · `donated_items` · `item_requests` · `souk_messages` · `job_opportunities` · `job_applications` · `volunteer_tasks` · `group_weddings` · `wedding_participants` · `wedding_join_requests` · `wedding_invitations` · `wedding_polls` · `wedding_votes` · `wedding_budgets` · `wedding_budget_items` · `wedding_shares` · `wedding_agreements` · `wedding_service_requests` · `wedding_messages` · `budget_plans` · `checklists` |
| **محجوبة عمداً** | 12 | **سريّة:** `eligibility_assessments` · `dedup_fingerprints` — **حساسة:** `reports` · `partner_verifications` · `ambassadors` · `ambassador_tasks` · `charter_pledges` · `partner_businesses` · `volunteer_profiles` · `content_articles` · `wedding_mutes` — **بنية تحتية:** `webhook_events` |

**السبب:** نشر جدول لا يملك المشترك قراءته يبثّ ما منعته المنح. **`tests/{0021,0029}`** يثبتان الانتماء **وعدم انتماء السريّة**.
**لـP18b:** `SUBSCRIBED` قد يُطلق قبل تأكيد السيرفر إلا بـ**`postgres_changes_options.wait: true`**.

---

## 18) الدوال الجديدة وخريطة الاختبارات الكاملة (38 · 175)

### 18.1 RPCs عامة — 9 إضافات في P18a (ومع `verify_audit_chain` من `0015` ⇒ **10 في `public`**)

| الدالة | المهاجرة | الغرض | المنح |
|---|---|---|---|
| `append_my_audit(text,text,jsonb)` | `0043` | إلحاق حدث المستخدم · **يختم الفاعل خادمياً** · ملكية الهدف إلزامية | authenticated · service_role |
| `my_application_timeline(uuid)` | `0043` | خط زمني لطلب يملكه المستدعي · أحداث `application.*` فقط | authenticated · service_role |
| **`submit_application(uuid,bigint,text,jsonb,jsonb,jsonb,jsonb,text)`** | `0044` | **ذرّي:** طلب + مستندات + تقييم + بصمات + موافقات + تدقيق · رقم مرجعي من تسلسل | authenticated · service_role |
| **`create_donation_intent(uuid,bigint,text,boolean,text)`** | `0045` | idempotent بمفتاح (donor,key) | authenticated · service_role |
| **`confirm_disbursement_received(uuid,text,text)`** | `0046` | تأكيد/اعتراض المستفيد · يعيد المحور المشتق | authenticated · service_role |
| **`expire_offers(timestamptz)`** | `0047` | كنس العروض المنتهية · idempotent | **service_role فقط** |
| **`export_my_data()`** | `0048` | صفوف المالك فقط · بلا طرف آخر · بلا تقييم | authenticated · service_role |
| **`request_account_deletion()`** | `0048` | أرشفة + إخفاء هوية + إبطال · `retentionDays: null` | authenticated · service_role |
| **`record_webhook_event(text,text,text)`** | `0049` | `true` أول تسليم · `false` مكرر | **service_role فقط** |

> **سبع دوال في P18a.3 لا ست** — `record_webhook_event` مُضافة (تصحيح معلن).

### 18.2 مساعدات `private` (17 إضافة)

**الطبقة 1 (`0024`·`0025`·`0027`·`0037`):** `axis_rank` · `recompute_disbursement_axis` · `disbursements_axis_trigger` · `disbursements_guard` · `touch_updated_at` · `donations_client_guard` · `small_number_threshold` · `owns_partner` · `owns_souk_item` · `souk_request_party` · `owns_job` · `wedding_member_role` · `is_wedding_member` · `wedding_can_edit` · `owns_volunteer_profile` · `owns_ambassador` · `owns_audit_target`.
**`donations_client_guard` ليس `SECURITY DEFINER`** — يعتمد `current_user` (ADR-0016).
**`touch_updated_at`** مربوط بـ5 جداول في `0024`؛ جداول P18a.2 تضبط `updated_at` عبر المنح.

### 18.3 خريطة الاختبارات — 38 ملفاً · 175 توكيداً

| الملف | # | | الملف | # | | الملف | # |
|---|---:|---|---|---:|---|---|---:|
| `0000_pgtap_setup` | 1 | | `0013_allowed_write_returns` | 2 | | `0026_..._status_guard` | 8 |
| `0001_rls_enabled` | 2 | | `0014_invitation_ttl_policy` | 4 | | `0027_..._views` | 6 |
| `0002_grants_matrix` | 4 | | `0015_layer1_setup` | 1 | | `0028_storage_policies` | 5 |
| `0003_aal1_rejected` | 3 | | `0016_layer1_rls_and_grants` | 3 | | `0029_..._realtime` | 2 |
| `0004_enums_match_contracts` | 5 | | `0017_layer1_owner_isolation` | 7 | | `0030_mobile_audit_settings` | 5 |
| `0005_per_role_visibility` | 12 | | `0018_layer1_status_guard` | 6 | | `0031_..._enums` | 17 |
| `0006_sod_enforced` | 4 | | `0019_maker_checker` | 3 | | `0032_submit_application_rpc` | **7** |
| `0007_no_self_grant` | 2 | | `0020_disbursement_axis` | 5 | | `0033_donation_intent_rpc` | 4 |
| `0008_assignments_readable` | 2 | | `0021_layer1_realtime` | 2 | | `0034_confirm_disbursement_rpc` | 5 |
| `0009_audit_immutable` | 3 | | `0022_layer1_enums` | 10 | | `0035_expire_offers_rpc` | 3 |
| `0010_chain_integrity` | 4 | | `0023_layer1_p2_setup` | 1 | | `0036_account_lifecycle_rpc` | 6 |
| `0011_chain_no_fork` | 2 | | `0024_..._rls_grants` | 4 | | `0037_webhook_replay` | 4 |
| `0012_seed_guard` | 3 | | `0025_..._owner_isolation` | 8 | | **المقيس** | **175** |

**المجاميع:** 53 (AD09) + 37 (P18a.1) + 56 (P18a.2) + 29 (P18a.3) = **175** · `Result: PASS`.
**الحاضنة الإضافية (`0015`·`0023`):** `tests.make_user` · `tests.as_user` · `tests.make_program` · `tests.make_application` · `tests.make_partner` · `tests.make_item` · `tests.make_wedding`.
**قواعد القياس:** المنع بمنح ⇒ `throws_ok('42501')` · الكتابة بـ`returning` · توكيدات عليا لا داخل `DO` · إثبات كتابة جدول سري تحت `as_superuser`.

---

## 19) `0050` — فلتر الأرشفة: من السياسة إلى القراءة

**السبب المُقاس:** `deleted_at is null` داخل سياسة SELECT يجعل **الأرشفة نفسها** تفشل، لأن **Postgres يُطبّق شرط SELECT على الصف الجديد في UPDATE** ⇒ `42501 new row violates row-level security policy`.

| الجدول | قبل `0050` | بعد `0050` |
|---|---|---|
| `profiles` | SELECT: `user_id = auth.uid() and deleted_at is null` | SELECT: **`user_id = auth.uid()`** |
| `assistance_applications` | SELECT: `applicant_id = auth.uid() and deleted_at is null` | SELECT: **`applicant_id = auth.uid()`** |
| `donations` | SELECT: `donor_id = auth.uid() and deleted_at is null` | SELECT: **`donor_id = auth.uid()`** |

**لم يُمسّ:** الملكية · `WITH CHECK` للإدراج · **منع كتابة الحالات عمودياً (§14)** · أي منح · أي جدول آخر.
**الفلتر انتقل إلى المُهايئ:** `.is('deleted_at', null)` في كل قراءة ⇒ `getById ⇒ null` بعد الأرشفة.

**🔴 دلالة أمنية معلَنة:** **الإخفاء تضييق قراءة لا ضابط أمان.** صف مؤرشف **مقروء لمالكه** عبر API مباشر؛ RLS يمنع غير المالك فقط.
**الأعداد:** **57 جدولاً · 38 ملف pgTAP / 175 توكيداً** — **`0050` لم يضف جدولاً ولا اختباراً** (B29).
**الوسم:** **`gate-G7a1`** — و`db-contracts.yml` في الموبايل يستنسخه لا `gate-G7a`.

---

## 20) `0051` — حد المعدل (`edge_rate_limits` + `consume_rate_limit`)

| العمود | النوع | ملاحظة |
|---|---|---|
| `bucket_key` | `text` | **PK جزئي** — `<function>:<actor uuid>` · **بلا IP/بريد/حمولة** |
| `window_start` | `timestamptz` | **PK جزئي** — نافذة ثابتة |
| `hits` | `integer` | `check (hits >= 0)` |
| `updated_at` | `timestamptz` | — |

**الضوابط:** RLS مفعّلة **بلا سياسة** (رفض افتراضي) · **revoke عن `public/anon/authenticated`** · **grant لـ`service_role` فقط** · **غير منشور Realtime** · **لا تسلسل** (PK مركّب).

**`consume_rate_limit(p_key text, p_limit int, p_window_seconds int) → jsonb`:** `SECURITY DEFINER` · `search_path=''` · upsert ذرّي (`hits = r.hits + 1`) ⇒ **المتزامنون لا يمرّون معاً** · **يحذف النوافذ الأقدم من نافذتين** لكل مفتاح ⇒ **لا جدولة ولا يقع تحت `#7`** · يرفض المفتاح الفارغ/الحد غير الموجب/النافذة غير الموجبة بـ`22023` · يعيد `{allowed, hits, limit, windowStart, resetAt}`.
**المنح:** `revoke … from public, anon, authenticated` · `grant execute … to service_role` ⇒ **جلسة التطبيق لا تناديه**.

**الفشل ⇒ رفض:** `_shared/rate-limit.ts` يعيد `null` عند خطأ الـRPC، والدالة ترد **503** — **لا سماح عند تعطّل الضابط**.

**الاختبارات:** `0043_rate_limit_negative.sql` (**7**) — RLS · صفر منح · غير منشور · رفض تنفيذ التطبيق · أول نداءين مسموحان · مفتاح فارغ مرفوض.
**العدّادات:** `0016` **57⇒58** · `0024`/`0029` **غير متأثرين** (يعدّان أسماءً محددة).

**الأعداد النهائية:** **51 مهاجرة · 58 جدولاً · 44 ملف pgTAP / 219 توكيداً · 11 دالة Edge**.
