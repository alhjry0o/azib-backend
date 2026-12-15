-- AD09.2 — layer 0 identity and authorization (6 of 13 tables).
create table public.roles (
  id            text primary key,
  label_key     text not null,
  is_privileged boolean not null default false,
  is_executive  boolean not null default true
);

create table public.permissions (
  id           text primary key,
  module       public.module_key not null,
  resource     text not null,
  action       text not null,
  is_sensitive boolean not null default false,
  label_key    text not null
);

create table public.role_permissions (
  role_id       text not null references public.roles (id) on delete restrict,
  permission_id text not null references public.permissions (id) on delete restrict,
  primary key (role_id, permission_id)
);

create table public.staff_profiles (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null unique references auth.users (id) on delete restrict,
  display_name text not null,
  status       public.staff_status not null default 'invited',
  mfa_required boolean not null default true,
  data_origin  public.data_origin not null default 'real',
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table public.staff_role_assignments (
  id                uuid primary key default gen_random_uuid(),
  staff_id          uuid not null references public.staff_profiles (id) on delete restrict,
  role_id           text not null references public.roles (id) on delete restrict,
  regions           text[] not null default '{}',
  starts_at         timestamptz not null default now(),
  ends_at           timestamptz,
  revoked_at        timestamptz,
  revoked_by        uuid references public.staff_profiles (id) on delete restrict,
  granted_by        uuid not null references public.staff_profiles (id) on delete restrict,
  second_approver_id uuid references public.staff_profiles (id) on delete restrict,
  reason_key        text not null,
  created_at        timestamptz not null default now(),
  constraint staff_role_window_valid check (ends_at is null or ends_at > starts_at),
  constraint staff_revocation_attributed check (revoked_at is null or revoked_by is not null)
);

create index staff_role_assignments_staff_role_idx
  on public.staff_role_assignments (staff_id, role_id);
create index staff_role_assignments_live_idx
  on public.staff_role_assignments (staff_id) where revoked_at is null;

create table public.access_grants (
  id            uuid primary key default gen_random_uuid(),
  staff_id      uuid not null references public.staff_profiles (id) on delete restrict,
  permission_id text not null references public.permissions (id) on delete restrict,
  status        public.access_grant_status not null default 'requested',
  reason_key    text not null,
  requested_at  timestamptz not null default now(),
  approved_by   uuid references public.staff_profiles (id) on delete restrict,
  starts_at     timestamptz,
  expires_at    timestamptz,
  revoked_at    timestamptz,
  created_at    timestamptz not null default now(),
  constraint access_grant_window_valid check (expires_at is null or starts_at is null or expires_at > starts_at)
);

create index access_grants_staff_status_idx on public.access_grants (staff_id, status);
