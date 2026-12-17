-- P18a.2 — group weddings, members, join requests, invitations, polls, votes (6).
create table public.group_weddings (
  id uuid primary key default gen_random_uuid(),
  title_key text not null, title text, description text, description_key text,
  scheduled_date timestamptz not null, alternate_date timestamptz,
  capacity integer not null check (capacity > 0),
  target_count integer check (target_count is null or target_count > 0),
  max_group_size integer check (max_group_size is null or max_group_size > 0),
  status public.wedding_status not null default 'draft',
  organizer_id uuid references auth.users (id) on delete restrict,
  co_organizer_ids uuid[] not null default '{}',
  governorate_id text, district_id text, city text,
  withdrawal_policy_version text, budget_version integer, agreement_id uuid,
  cancellation_reason_key text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index group_weddings_organizer_idx on public.group_weddings (organizer_id);

create table public.wedding_participants (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  user_id uuid not null references auth.users (id) on delete restrict,
  role public.wedding_group_role not null default 'member',
  status public.wedding_member_status not null default 'active',
  display_name_consent boolean not null default false,
  joined_at timestamptz not null default now(), withdrawn_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (group_id, user_id)
);
create index wedding_participants_user_idx on public.wedding_participants (user_id);

create table public.wedding_join_requests (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  user_id uuid not null references auth.users (id) on delete restrict,
  message text not null, display_name_consent boolean not null default false,
  status public.wedding_join_request_status not null default 'pending',
  reason_key text, decided_by uuid, decided_at timestamptz,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_join_requests_group_idx on public.wedding_join_requests (group_id);

create table public.wedding_invitations (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  inviter_id uuid not null references auth.users (id) on delete restrict,
  invitee_id uuid not null references auth.users (id) on delete restrict,
  status public.group_invitation_status not null default 'pending',
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_invitations_invitee_idx on public.wedding_invitations (invitee_id);

create table public.wedding_polls (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.group_weddings (id) on delete restrict,
  question_key text not null, kind public.wedding_poll_kind not null,
  options jsonb not null, deadline timestamptz not null,
  quorum_percent integer not null check (quorum_percent between 1 and 100),
  tie_break public.wedding_tie_break_rule not null,
  status public.wedding_poll_status not null default 'open',
  created_by_id uuid not null references auth.users (id) on delete restrict,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index wedding_polls_group_idx on public.wedding_polls (group_id);

create table public.wedding_votes (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references public.wedding_polls (id) on delete restrict,
  user_id uuid not null references auth.users (id) on delete restrict,
  option_id text not null, cast_at timestamptz not null default now(),
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (poll_id, user_id)
);
