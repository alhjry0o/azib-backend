-- AD09.2 — layer 0 audit + settings (4 of 13 tables). Total = 13.
create table public.policy_versions (
  id           uuid primary key default gen_random_uuid(),
  key          text not null,
  version      integer not null check (version > 0),
  status       public.policy_version_status not null default 'draft',
  value        jsonb not null,
  published_by uuid references public.staff_profiles (id) on delete restrict,
  published_at timestamptz,
  created_at   timestamptz not null default now(),
  unique (key, version)
);

create table public.system_settings (
  key                      text primary key,
  value                    jsonb not null,
  updated_at               timestamptz not null default now(),
  updated_by               uuid references public.staff_profiles (id) on delete restrict,
  active_policy_version_id uuid references public.policy_versions (id) on delete restrict
);

-- The `environment` row is deliberately NOT created by any migration.
-- The seed guard is fail-closed until an operator/CI inserts it explicitly.

create table public.audit_logs (
  seq         bigint generated always as identity primary key,
  id          uuid not null unique default gen_random_uuid(),
  actor_id    uuid,
  actor_kind  text not null,
  action      text not null,
  target      text not null,
  meta        jsonb not null default '{}'::jsonb,
  data_origin public.data_origin not null default 'real',
  created_at  timestamptz not null default now(),
  prev_hash   text not null unique,
  row_hash    text not null unique
);

create index audit_logs_seq_desc_idx on public.audit_logs (seq desc);

create table public.audit_anchors (
  id          uuid primary key default gen_random_uuid(),
  seq         bigint not null unique,
  row_hash    text not null,
  anchored_at timestamptz not null default now(),
  anchored_by uuid references public.staff_profiles (id) on delete restrict,
  note_key    text
);
