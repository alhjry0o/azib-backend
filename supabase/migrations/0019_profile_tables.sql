-- P18a.1 — profile domain (4 tables). ONE table per entity: the public/private
-- split proposed by the HRD is rejected — visibility is solved by views, not
-- by duplicating a row across two tables (owner correction #2).

create table public.locations (
  id         text primary key,
  parent_id  text references public.locations (id) on delete restrict,
  level      public.location_level not null,
  name_key   text not null,
  created_at timestamptz not null default now()
);
create index locations_parent_idx on public.locations (parent_id);

create table public.profiles (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null unique references auth.users (id) on delete restrict,
  display_name   text not null check (length(btrim(display_name)) between 1 and 100),
  gender         public.profile_gender not null default 'unspecified',
  marital_status public.marital_status not null default 'single',
  -- Deepest location id; the chain is derived client-side (ADR-0019).
  city           text references public.locations (id) on delete restrict,
  -- PII. Never exposed by a public projection.
  phone          text check (phone is null or length(phone) <= 30),
  data_origin    public.data_origin not null default 'real',
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  deleted_at     timestamptz
);

create table public.user_roles (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete restrict,
  role        public.app_role not null,
  granted_at  timestamptz not null default now(),
  revoked_at  timestamptz,
  data_origin public.data_origin not null default 'real',
  unique (user_id, role)
);
create index user_roles_user_idx on public.user_roles (user_id) where revoked_at is null;

create table public.consents (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete restrict,
  kind        public.consent_kind not null,
  -- Optional subject (e.g. an application id for publication consent).
  subject_id  uuid,
  version     text not null,
  granted_at  timestamptz not null default now(),
  revoked_at  timestamptz,
  data_origin public.data_origin not null default 'real',
  constraint consent_revocation_ordered check (revoked_at is null or revoked_at >= granted_at)
);
create index consents_user_kind_idx on public.consents (user_id, kind);
create unique index consents_publication_subject_idx
  on public.consents (user_id, subject_id)
  where kind = 'publication' and subject_id is not null;
