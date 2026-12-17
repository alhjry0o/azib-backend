-- P18a.2 — notifications, content, charter, saves, reports (5 tables).
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete restrict,
  title_key text not null, body_key text not null,
  read boolean not null default false,
  type text, priority public.notification_priority, category text, deep_link text,
  body_params jsonb,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index notifications_user_idx on public.notifications (user_id, created_at desc);

create table public.content_articles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique, title_key text not null, body_key text not null,
  category text, body_markdown_key text, summary_key text,
  reading_minutes integer check (reading_minutes is null or reading_minutes >= 0),
  video_url text, reviewer_name text, reviewed_at timestamptz, source_keys text[],
  -- Server-side publication gate. Not part of the mobile contract.
  published_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table public.charter_pledges (
  id uuid primary key default gen_random_uuid(),
  initiative_key text not null,
  user_id uuid not null references auth.users (id) on delete restrict,
  clause_keys text[] not null,
  consented_at timestamptz not null default now(), withdrawn_at timestamptz,
  name_display_consent boolean not null default false,
  name_display_consented_at timestamptz, name_display_withdrawn_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (initiative_key, user_id)
);

create table public.saved_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete restrict,
  kind public.saved_item_kind not null,
  ref_id text not null,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (user_id, kind, ref_id)
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  kind public.report_target_kind not null,
  target_id uuid not null,
  reporter_id uuid not null references auth.users (id) on delete restrict,
  reason_key text not null, detail text not null,
  status public.report_status not null default 'open',
  resolved_by uuid, resolved_at timestamptz, resolution_key text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index reports_target_idx on public.reports (kind, target_id);
create index reports_reporter_idx on public.reports (reporter_id);
