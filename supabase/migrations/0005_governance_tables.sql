-- AD09.2 — layer 0 governance (3 of 13 tables).
create table public.sod_rules (
  id             text primary key,
  kind           public.sod_rule_kind not null,
  actions        public.sod_action[],
  code           text not null,
  allow_override boolean not null default false,
  -- No bypass row may ever exist: not for super_admin, not for a JIT session.
  constraint sod_rules_never_overridable check (allow_override = false)
);

comment on column public.sod_rules.actions is
  'NULL means the rule applies to every SoD action.';

create table public.staff_invitations (
  id          uuid primary key default gen_random_uuid(),
  email       text not null,
  invited_by  uuid not null references public.staff_profiles (id) on delete restrict,
  role_id     text not null references public.roles (id) on delete restrict,
  regions     text[] not null default '{}',
  status      public.invitation_status not null default 'pending',
  -- Hash only. A raw invitation token is never stored.
  token_hash  text not null,
  expires_at  timestamptz not null,
  accepted_at timestamptz,
  revoked_at  timestamptz,
  created_at  timestamptz not null default now()
);

create unique index staff_invitations_pending_email_idx
  on public.staff_invitations (email) where status = 'pending';

create table public.login_events (
  id              uuid primary key default gen_random_uuid(),
  staff_id        uuid references public.staff_profiles (id) on delete restrict,
  outcome         public.login_event_outcome not null,
  aal             text,
  -- Fingerprints only: never a raw IP and never a raw User-Agent.
  ip_hash         text,
  user_agent_hash text,
  occurred_at     timestamptz not null default now(),
  data_origin     public.data_origin not null default 'real'
);

create index login_events_staff_time_idx on public.login_events (staff_id, occurred_at desc);
