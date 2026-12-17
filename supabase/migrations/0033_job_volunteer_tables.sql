-- P18a.2 — jobs, applications, volunteer profiles and tasks (4 tables).
create table public.job_opportunities (
  id uuid primary key default gen_random_uuid(),
  title_key text not null, title text,
  partner_id uuid references public.partner_businesses (id) on delete restrict,
  publisher_id uuid references auth.users (id) on delete restrict,
  publisher_name text, publisher_terms_accepted_at timestamptz,
  status public.job_status not null default 'draft',
  description text, category text, governorate_id text, district_id text,
  work_type public.job_work_type, schedule public.job_schedule,
  salary_min bigint check (salary_min is null or salary_min between 0 and 9007199254740991),
  salary_max bigint check (salary_max is null or salary_max between 0 and 9007199254740991),
  requirements text[], application_method public.job_application_method,
  application_instructions text, deadline timestamptz, expires_at timestamptz,
  rejection_reason_key text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint job_salary_window check (salary_min is null or salary_max is null or salary_max >= salary_min)
);
create index job_opportunities_publisher_idx on public.job_opportunities (publisher_id);
create index job_opportunities_status_idx on public.job_opportunities (status);

create table public.job_applications (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.job_opportunities (id) on delete restrict,
  applicant_id uuid not null references auth.users (id) on delete restrict,
  headline text not null, message text not null,
  cv_file_id text,
  status public.job_application_status not null default 'submitted',
  submitted_at timestamptz not null default now(),
  viewed_at timestamptz, shortlisted_at timestamptz, rejected_at timestamptz,
  hired_at timestamptz, withdrawn_at timestamptz,
  reason_key text, decided_by uuid,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (job_id, applicant_id)
);
create index job_applications_applicant_idx on public.job_applications (applicant_id);

create table public.volunteer_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users (id) on delete restrict,
  skill_key text not null,
  status public.volunteer_status not null default 'active',
  governorate_ids text[], skills text[], help_types public.volunteer_help_type[],
  availability boolean[], note text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  constraint availability_grid check (availability is null or cardinality(availability) = 21)
);

create table public.volunteer_tasks (
  id uuid primary key default gen_random_uuid(),
  volunteer_id uuid not null references public.volunteer_profiles (id) on delete restrict,
  kind public.volunteer_task_kind not null,
  governorate_id text not null, title_key text not null,
  status public.volunteer_task_status not null default 'assigned',
  accepted_at timestamptz, declined_at timestamptz, completed_at timestamptz,
  reviewed_at timestamptz, cancelled_at timestamptz,
  report text,
  timeliness_score integer check (timeliness_score is null or timeliness_score between 1 and 5),
  completion_score integer check (completion_score is null or completion_score between 1 and 5),
  rating_note text, rated_by uuid, reason_key text,
  data_origin public.data_origin not null default 'real',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index volunteer_tasks_volunteer_idx on public.volunteer_tasks (volunteer_id);
create index volunteer_tasks_region_idx on public.volunteer_tasks (governorate_id);
