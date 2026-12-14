# DATABASE_SCHEMA — الطبقة 0 (AD09)

> **تصميم معتمد قبل التنفيذ.** المهاجرات في AD09.2 والاختبارات في AD09.3.
> **13 جدولاً · صفر جدول تطبيق.** الطبقة 1 لـMobile P18، الطبقة 2 لـAD25.
> **مستودع عام:** لا أسرار ولا بيانات حقيقية. الأمثلة بمعرّفات مُختلَقة.

---

## 1) السكيمات والامتدادات

| السكيما | الغرض | مكشوفة لـPostgREST |
|---|---|---|
| `public` | جداول الطبقة 0 الـ13 + مناظير `my_*` | **نعم** |
| **`private`** | `has_permission` · `has_role` · مساعدات | **لا — ممنوع كشفها** |
| `extensions` | `pgcrypto` · `pg_trgm` · `unaccent` (+`pgtap` في الاختبارات فقط) | لا |
| `auth` | يديرها GoTrue | حسب الافتراضي |

**الامتدادات في مهاجرة مستقلة:** `create extension if not exists pgcrypto with schema extensions;` ومثلها `pg_trgm` و`unaccent`.
**`pgtap` لا يُنشأ في مهاجرة إنتاج** — يُنشئه مُشغّل الاختبارات (ADR-0009).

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
    uuid revoked_by
    uuid granted_by
    uuid second_approver_id
    text reason_key
  }
  access_grants {
    uuid id PK
    uuid staff_id FK
    text permission_id FK
    access_grant_status status
    text reason_key
    timestamptz starts_at
    timestamptz expires_at
    timestamptz revoked_at
    uuid approved_by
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
    invitation_status status
    text token_hash
    timestamptz expires_at
  }
  login_events {
    uuid id PK
    uuid staff_id FK
    login_event_outcome outcome
    text aal
    text ip_hash
    text user_agent_hash
    timestamptz occurred_at
  }
  audit_logs {
    bigint seq PK
    uuid id UK
    uuid actor_id
    text action
    text target
    jsonb meta
    text prev_hash UK
    text row_hash UK
    timestamptz created_at
    data_origin data_origin
  }
  audit_anchors {
    uuid id PK
    bigint seq UK
    text row_hash
    timestamptz anchored_at
    uuid anchored_by
  }
  system_settings {
    text key PK
    jsonb value
    uuid active_policy_version_id FK
    timestamptz updated_at
  }
  policy_versions {
    uuid id PK
    text key
    int version
    policy_version_status status
    jsonb value
    uuid published_by
  }
```

> `audit_anchors.seq` **بلا مفتاح أجنبي** إلى `audit_logs` — مرساة مستقلة تُثبت رأس السلسلة ولا تُقيّد الإلحاق.

---

## 3) Enums

### 3.1 مولّدة من contracts (يقارنها pgTAP حرفياً)

| النوع | العدد | المصدر في الـvendor |
|---|---|---|
| `admin_role` | **12** | `permissions/roles.js → ADMIN_ROLES` |
| `module_key` | **17** | `permissions/catalog.js → MODULE_KEYS` |
| `sod_action` | **4** | `sod/rules.js → SOD_ACTIONS` |
| `sod_rule_kind` | **5** | مشتق من `sod/rules.js → SOD_RULES[].kind` (distinct مرتّب) |
| `data_origin` | **2** | `schemas/common.js → DataOriginSchema.options` |

**لا قيمة تُكتب يدوياً.** المولّد يُخرج `create type … as enum (…)` من المصفوفات، واختبار pgTAP يقارن `enum_range` بالمصفوفة المرجعية عنصراً بعنصر.

### 3.2 محلية معلَنة (بنيوية لا سياسة · لا مقابل في contracts)

| النوع | القيم |
|---|---|
| `staff_status` | `invited` · `active` · `suspended` · `disabled` |
| `invitation_status` | `pending` · `accepted` · `expired` · `revoked` |
| `access_grant_status` | `requested` · `active` · `expired` · `revoked` |
| `policy_version_status` | `draft` · `published` · `superseded` |
| `login_event_outcome` | `success` · `failure` |

**لا مدة ولا نصاب ولا عتبة في أي نوع** — تلك سياسة معلّقة (`PROJECT_CONTEXT §8 B4`).

---

## 4) الجداول — قيود جوهرية

| الجدول | قيود إلزامية |
|---|---|
| `staff_profiles` | `user_id` **UNIQUE** references `auth.users(id)` · **لا INSERT لـ`authenticated`** (الإنشاء بدعوة Edge فقط) |
| `roles` / `permissions` | بذرة مولّدة · `id` نصّي من الكتالوج · **لا كتابة لـ`authenticated`** |
| `role_permissions` | PK مركّب · FK للطرفين · **لا كتابة لـ`authenticated`** |
| `staff_role_assignments` | `check (ends_at is null or ends_at > starts_at)` · `check (revoked_at is null or revoked_by is not null)` · **trigger قاعدة الشخصين**: دور مميّز ⇒ `second_approver_id not null` و`<> granted_by` · **trigger منع منح النفس**: `staff_id <> granted_by` |
| `access_grants` | `check (expires_at > starts_at)` · **مدة الرفع سياسة معلّقة** ⇒ لا default رقمي · `reason_key` إلزامي |
| `sod_rules` | **`check (allow_override = false)`** — لا مسار تجاوز حتى لـ`super_admin` |
| `staff_invitations` | **`token_hash` فقط — لا رمز خام** · فهرس فريد جزئي على `email` حيث `status='pending'` |
| `login_events` | **`ip_hash` و`user_agent_hash` فقط** — لا IP ولا UA خام |
| `audit_logs` | §8 · **إلحاق فقط** |
| `audit_anchors` | `UNIQUE(seq)` · **إلحاق فقط** |
| `system_settings` | `key` PK · صف `environment` **لا تُنشئه مهاجرة** |
| `policy_versions` | `UNIQUE(key, version)` · `check (version > 0)` · النشرصلاحية حساسة |

**النطاق الجغرافي:** `regions text[]` — **مصفوفة فارغة ⇒ نطاق عام**، ومصفوفة غير فارغة ⇒ قصر على تلك المناطق. تُفحص داخل `private.has_permission`.

---

## 5) الدوال (سكيما `private`)

```
private.has_permission(p_permission_id text, p_region_id text default null) returns boolean
private.has_role(p_role_id text) returns boolean
```

**خصائص إلزامية لكلتيهما:**
- `language plpgsql` · **`security definer`** · **`set search_path = ''`**.
- **كل اسم مؤهّل بالكامل** (`public.staff_role_assignments`, `auth.jwt()`, …).
- `revoke all on function … from public;` ثم `grant execute … to authenticated, service_role;`.
- **شرط aal2 داخل الدالة أيضاً**: `(select auth.jwt()->>'aal') = 'aal2'` وإلا `false`.
-Assignment ساري: `revoked_at is null` · `starts_at <= now()` · `(ends_at is null or ends_at > now())` · والنطاق يطابق `p_region_id` (أو `regions` فارغة).
- **رفع JIT ساري** يُضاف إلى الصلاحيات فقط عند `status='active'` وضمن النافذة الزمنية.
- **لا استثناء لـ`super_admin`**؛ ولا لجلسة مرفوعة عن قواعد SoD.

**المناظير:** `public.my_permissions` و`public.my_role_assignments` بـ**`security_invoker = true`** — وسيلة Edge للتحقق بهويّة المستخدم دون كشف `private`.

**توضيح لـ`invite-staff`:** يتحقق من صلاحية المستدعي بعميل يحمل JWT المستخدم عبر مناظير `my_*`، ثم ينشئ الحساب بعميل خدمي منفصل **بلا تمرير JWT المستخدم**. لا يُخلط العميلان في طلب واحد.

---

## 6) مصفوفة السياسات (RLS)

**كل جدول:** `enable row level security`. **`staff_role_assignments`: ENABLE بلا FORCE** (ADR-0006).

| الجدول | RESTRICTIVE (aal2) | Permissive للقراءة | Permissive للكتابة |
|---|---|---|---|
| `staff_profiles` | ✅ | صفّ المستخدم نفسه + من يملك `users.profile.read` | **لا شيء** (Edge فقط) |
| `roles` | ✅ | `using (true)` لـ`authenticated` | لا شيء |
| `permissions` | ✅ | `using (true)` | لا شيء |
| `role_permissions` | ✅ | `using (true)` | لا شيء |
| `staff_role_assignments` | ✅ | صفّ الموظف نفسه + `rbac.role.read` | `rbac.role.assign` + **قاعدة الشخصين في trigger** |
| `access_grants` | ✅ | صفّ الموظف + `rbac.grant.read` | طلب: الموظف نفسه · اعتماد: `rbac.role.assign` |
| `sod_rules` | ✅ | `using (true)` | لا شيء |
| `staff_invitations` | ✅ | `auth.account.read` | `auth.account.update` (Edge ينشئ فعلياً) |
| `login_events` | ✅ | صفّ الموظف + `auth.session.read` | INSERT للنظام/Edge فقط |
| `audit_logs` | ✅ | `audit.entry.read` | **INSERT فقط** بـ`with check` · **لا سياسة UPDATE/DELETE** |
| `audit_anchors` | ✅ | `audit.entry.read` | INSERT بـ`audit.integrity.verify` |
| `system_settings` | ✅ | `settings.config.read` | `settings.config.update` · النشر بـ`settings.policy.publish` |
| `policy_versions` | ✅ | `settings.policy.read` | `settings.policy.publish` |

**`anon`: لا سياسة ولا منح على أي جدول من الطبقة 0.**

**شكل سياسة aal2 (نمط رسمي):**
```
create policy staff_aal2_required on public.<table>
  as restrictive for all to authenticated
  using ((select auth.jwt()->>'aal') = 'aal2')
  with check ((select auth.jwt()->>'aal') = 'aal2');
```

---

## 7) مصفوفة المنح (ADR-0005)

**يبدأ كل شيء بـ:** `revoke all on all tables in schema public from anon, authenticated;`

| الجدول | `authenticated` | `service_role` |
|---|---|---|
| `staff_profiles` | SELECT (بلا INSERT/UPDATE/DELETE) | ALL |
| `roles` · `permissions` · `role_permissions` · `sod_rules` | SELECT | ALL |
| `staff_role_assignments` | SELECT · INSERT · UPDATE (الإبطال) | ALL |
| `access_grants` | SELECT · INSERT · UPDATE | ALL |
| `staff_invitations` | SELECT · UPDATE | ALL |
| `login_events` | SELECT | ALL |
| **`audit_logs`** | **SELECT · INSERT فقط** | **SELECT · INSERT فقط** |
| **`audit_anchors`** | **SELECT · INSERT فقط** | **SELECT · INSERT فقط** |
| `system_settings` | SELECT · UPDATE | ALL |
| `policy_versions` | SELECT · INSERT · UPDATE | ALL |

**`anon`: صفر منح.** **`revoke UPDATE, DELETE, TRUNCATE on audit_logs, audit_anchors from public, anon, authenticated, service_role;`**
**السلاسل (sequences):** منح `usage` حيث يلزم فقط.

---

## 8) سلسلة هاش التدقيق (ADR-0007)

**الأعمدة:** `seq bigint generated always as identity primary key` · `prev_hash text not null unique` · `row_hash text not null unique`.

**التكوين:** أول صف `prev_hash = repeat('0', 64)`.

**BEFORE INSERT (لكل صف):**
1. `perform pg_advisory_xact_lock(hashtext('audit_logs.chain')::bigint);` ⇒ **تسلسل الكتابة**.
2. آخر صف بترتيب `seq desc limit 1` ⇒ `prev_hash`؛ لا صف ⇒ 64 صفراً.
3. `canonical = jsonb_build_object('id',…,'actor_id',…,'action',…,'target',…,'meta',…,'data_origin',…,'created_at',…)` — **`jsonb` يرتّب المفاتيح حتمياً**.
4. `row_hash = encode(extensions.digest(prev_hash || canonical::text, 'sha256'), 'hex')`.

**منع التعديل:** `REVOKE UPDATE, DELETE, TRUNCATE` + **trigger BEFORE UPDATE OR DELETE OR TRUNCATE يرفع استثناءً** لكل الأدوار.

**`verify-audit-chain`** يعيد الحساب من التكوين ويقارن كل `prev_hash`/`row_hash`، ويُعيد `{ ok, length, headHash, brokenAtSeq }`.

**اختبار التزامن:** إدراجان متزامنان ⇒ **لا تفرّع** (`unique(prev_hash)` + القفل)، والسلسلة تُعاد حسابها بنجاح.

---

## 9) حارس البذر (ADR-0008)

داخل `supabase/seed.sql` **قبل أي إدراج**:
- اقرأ `public.system_settings` حيث `key='environment'`.
- **صف مفقود أو `value is null` ⇒ `raise exception`** (fail-closed).
- اسمح فقط عند `value->>'is_production' = 'false'` **و**`value->>'allow_seed' = 'true'`.
- كل إدراج **idempotent** (`on conflict do nothing` أو upsert).
- **كل صف بذرة `data_origin='demo'`** ما خلا صف البيئة نفسه.

**الصف لا تُنشئه مهاجرة** ⇒ البذر مرفوض افتراضياً؛ CI/المُشغّل يُدرجه صراحةً.

---

## 10) الفهارس وخريطة الاختبارات

**فهارس:** `staff_role_assignments(staff_id, role_id)` · فهرس جزئي للساري (`revoked_at is null`) · `access_grants(staff_id, status)` · `audit_logs(seq desc)` · `login_events(staff_id, occurred_at desc)` · فهرس `pg_trgm` على `staff_profiles.display_name` · فهرس `unaccent` للبحث الإداري.

| اختبار pgTAP | يقيس |
|---|---|
| `rls_enabled` | **لا جدول في `public` بلا RLS** |
| `grants_matrix` | **المنح مطابقة §7** · `anon` صفر منح |
| `aal1_rejected` | **aal1 مرفوض** على كل جدول حساس |
| `enums_match_contracts` | `enum_range` = مصفوفات contracts حرفياً |
| `per_role_visibility` | لكل دور من الـ12: ما يراه/لا يراه (**`is_empty` + بقاء الصف**) |
| `sod_enforced` | Maker≠Checker · Auditor حصري · شخصان · COI · **لا تجاوز لـsuper_admin** |
| `no_self_grant` | منع منح النفس (`throws_ok '42501'` أو trigger) |
| `assignments_readable` | **قراءة `staff_role_assignments` كدور staff تكتمل** (لا `42P17`) |
| `audit_immutable` | UPDATE/DELETE/TRUNCATE مرفوضة لكل الأدوار |
| `chain_integrity` | إعادة الحساب من التكوين مطابقة |
| `chain_no_fork` | **تزامن ⇒ لا تفرّع** |
| `seed_guard` | صف مفقود/NULL ⇒ رفض · صف إنتاج ⇒ رفض · إعادة تشغيل ⇒ لا تكرار |
| `allowed_write_returns` | كتابة مسموحة تُثبَت بـ**`returning`** لا `lives_ok` |

**التبديل:** `set local role authenticated;` + `set local request.jwt.claim.sub = '…';` + `set local request.jwt.claim.aal = 'aal2';`.
