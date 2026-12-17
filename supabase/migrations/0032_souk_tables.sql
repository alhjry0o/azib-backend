-- P18a.2 — souk items, requests, coordination messages (3 tables).
create table public.donated_items (
  id uuid primary key default gen_random_uuid(),
  donor_id uuid references auth.users (id) on delete restrict,
  title_key text not null, title text, category text not null, description text,
  status public.souk_status not null default 'draft',
  condition public.souk_condition,
  governorate_id text, district_id text,
  delivery_method public.souk_delivery_method,
  image_file_ids text[], image_fingerprints text[],
  estimated_value bigint check (estimated_value is null or estimated_value between 0 and 9007199254740991),
  no_resale_consent_at timestamptz,
  reserved_for_request_id uuid, expires_at timestamptz, rejection_reason_key text,
  duplicate_flag boolean not null default false, sale_word_flag boolean not null default false,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index donated_items_donor_idx on public.donated_items (donor_id);
create index donated_items_status_idx on public.donated_items (status);

create table public.item_requests (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.donated_items (id) on delete restrict,
  requester_id uuid not null references auth.users (id) on delete restrict,
  reason text not null,
  status public.souk_request_status not null default 'pending',
  decided_by uuid, decided_at timestamptz, reason_key text,
  handover_code text,
  donor_contact_consent boolean not null default false,
  recipient_contact_consent boolean not null default false,
  donor_confirmed_at timestamptz, recipient_confirmed_at timestamptz, handed_over_at timestamptz,
  rating integer check (rating is null or rating between 1 and 5),
  rating_note text, rated_by uuid, rated_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index item_requests_item_idx on public.item_requests (item_id);
create index item_requests_requester_idx on public.item_requests (requester_id);

create table public.souk_messages (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.item_requests (id) on delete restrict,
  author_id uuid not null references auth.users (id) on delete restrict,
  text text not null,
  status public.chat_message_status not null default 'visible',
  reported_by uuid[] not null default '{}', removed_by uuid,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index souk_messages_request_idx on public.souk_messages (request_id, created_at);
