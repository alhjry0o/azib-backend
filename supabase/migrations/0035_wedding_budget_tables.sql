-- P18a.2 — budget versions, items, approvals, agreements, service requests, chat (6).
create table public.wedding_budgets (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  version integer not null check (version > 0),
  status public.wedding_budget_version_status not null default 'draft',
  split_mode public.wedding_split_mode not null default 'equal',
  weights jsonb not null default '[]'::jsonb,
  custom_shares jsonb not null default '[]'::jsonb,
  adopted_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (group_id, version)
);

create table public.wedding_budget_items (
  id uuid primary key default gen_random_uuid(),
  version_id uuid not null references public.wedding_budgets (id) on delete restrict,
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  category public.wedding_budget_category not null,
  label_key text not null,
  amount bigint not null check (amount between 0 and 9007199254740991),
  scope public.wedding_budget_scope not null default 'shared',
  member_id uuid, offer_id uuid,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_budget_items_version_idx on public.wedding_budget_items (version_id);

create table public.wedding_shares (
  id uuid primary key default gen_random_uuid(),
  version_id uuid not null references public.wedding_budgets (id) on delete restrict,
  user_id uuid not null references auth.users (id) on delete restrict,
  approved boolean not null default false, approved_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (version_id, user_id)
);

create table public.wedding_agreements (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  version_id uuid not null references public.wedding_budgets (id) on delete restrict,
  summary_key text not null,
  acknowledgements uuid[] not null default '{}',
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_agreements_group_idx on public.wedding_agreements (group_id);

create table public.wedding_service_requests (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  partner_id uuid not null references public.partner_businesses (id) on delete restrict,
  category_key text not null, message text not null,
  status public.wedding_service_request_status not null default 'sent',
  reply text, decided_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_service_requests_group_idx on public.wedding_service_requests (group_id);

create table public.wedding_messages (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  author_id uuid not null references auth.users (id) on delete restrict,
  text text not null,
  status public.chat_message_status not null default 'visible',
  reported_by uuid[] not null default '{}', removed_by uuid,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_messages_group_idx on public.wedding_messages (group_id, created_at);

create table public.wedding_mutes (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  user_id uuid not null references auth.users (id) on delete restrict,
  muted_by uuid not null references auth.users (id) on delete restrict,
  until timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (group_id, user_id)
);
