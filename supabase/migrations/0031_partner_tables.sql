-- P18a.2 — partners, offers, verifications, ambassadors (4 tables).
create table public.partner_businesses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users (id) on delete restrict,
  display_name text not null, category text not null,
  status public.partner_status not null default 'draft',
  description text, governorate_id text, district_id text, city text,
  contact_phone text, whatsapp text, image_file_ids text[],
  terms_accepted_at timestamptz,
  verification_id uuid, verified_at timestamptz, reverify_after timestamptz,
  rejection_reason_key text, suspension_reason_key text,
  latitude double precision, longitude double precision,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index partner_businesses_owner_idx on public.partner_businesses (owner_id);

create table public.partner_verifications (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid not null references public.partner_businesses (id) on delete restrict,
  submitted_by uuid not null references auth.users (id) on delete restrict,
  status public.partner_verification_status not null default 'pending',
  document_file_ids text[] not null default '{}',
  decided_by uuid, decided_at timestamptz, reason_key text, valid_until timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index partner_verifications_partner_idx on public.partner_verifications (partner_id, created_at desc);

create table public.partner_offers (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid not null references public.partner_businesses (id) on delete restrict,
  title_key text not null, title text,
  discount_percent integer not null check (discount_percent between 0 and 100),
  discount_type public.offer_discount_type, discount_value bigint check (discount_value is null or discount_value between 0 and 9007199254740991),
  discount_placeholder boolean not null default false,
  status public.offer_status not null default 'draft',
  audience public.offer_audience, products text[], terms text,
  valid_from timestamptz, valid_until timestamptz,
  image_file_ids text[], category text, governorate_id text,
  rejection_reason_key text, published_at timestamptz, review_requested_at timestamptz,
  view_count bigint not null default 0,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index partner_offers_partner_idx on public.partner_offers (partner_id);
create index partner_offers_status_idx on public.partner_offers (status);

create table public.ambassadors (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users (id) on delete restrict,
  governorate_ids text[] not null default '{}',
  motivation text not null,
  status public.ambassador_application_status not null default 'pending',
  decided_by uuid, decided_at timestamptz, reason_key text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table public.ambassador_tasks (
  id uuid primary key default gen_random_uuid(),
  ambassador_id uuid not null references public.ambassadors (id) on delete restrict,
  kind public.ambassador_task_kind not null,
  governorate_id text not null, title_key text not null,
  status public.ambassador_task_status not null default 'assigned',
  nominated_partner_id uuid, photo_file_ids text[] not null default '{}',
  submitted_at timestamptz, decided_by uuid, decided_at timestamptz, reason_key text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index ambassador_tasks_amb_idx on public.ambassador_tasks (ambassador_id);
