-- P18a.2 — personal budget plans and preparation checklists (2 tables).
create table public.budget_plans (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete restrict,
  name text not null,
  lines jsonb not null default '[]'::jsonb,
  saved_amount bigint not null default 0 check (saved_amount between 0 and 9007199254740991),
  target_date timestamptz,
  currency text not null default 'YER' check (currency = 'YER'),
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index budget_plans_owner_idx on public.budget_plans (owner_id);

create table public.checklists (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete restrict,
  template_key text not null, title_key text not null,
  items jsonb not null default '[]'::jsonb,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index checklists_owner_idx on public.checklists (owner_id);
