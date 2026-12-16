# DATABASE_SCHEMA — الطبقة 0 (AD09)

> **مُطابَق للتنفيذ المُنجَز:** **16 مهاجرة (0001–0016)** · **15 ملف pgTAP / 53 توكيداً · PASS**.
> **13 جدولاً · صفر جدول تطبيق.** الطبقة 1 لـMobile P18، الطبقة 2 لـAD25.
> **مستودع عام:** لا أسرار ولا بيانات حقيقية.

---

## 1) السكيمات والامتدادات

| السكيما | الغرض | مكشوفة لـPostgREST |
|---|---|---|
| `public` | جداول الطبقة 0 الـ13 + مناظير `my_*` + `verify_audit_chain()` | **نعم** |
| **`private`** | `has_permission` · `has_role` · `audit_chain_assign` · `audit_chain_payload` · `audit_forbid_mutation` · `enforce_*_sod` · `staff_invitation_ttl_days` · `staff_invitations_set_expiry` | **لا — ممنوع كشفها** |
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

## 10) الفهارس وخريطة الاختبارات (15 ملفاً · 53 توكيداً)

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
