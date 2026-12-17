-- P18a.1 — assistance domain (5 tables).
-- Amounts are whole YER. bigint capped at the largest JS-safe integer so the
-- value survives PostgREST -> number without silent precision loss.

create table public.assistance_programs (
  id              uuid primary key default gen_random_uuid(),
  name_key        text not null,
  description_key text not null,
  status          public.program_status not null default 'draft',
  kind            public.program_kind,
  min_amount      bigint not null check (min_amount between 0 and 9007199254740991),
  max_amount      bigint not null check (max_amount between 0 and 9007199254740991),
  currency        text not null default 'YER' check (currency = 'YER'),
  data_origin     public.data_origin not null default 'real',
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  constraint program_amount_window check (max_amount >= min_amount)
);

create table public.assistance_applications (
  id                  uuid primary key default gen_random_uuid(),
  applicant_id        uuid not null references auth.users (id) on delete restrict,
  program_id          uuid not null references public.assistance_programs (id) on delete restrict,
  status              public.application_status not null default 'draft',
  appeal_status       public.appeal_status not null default 'none',
  -- DERIVED server-side from ALL disbursements. Never written by a client.
  disbursement_status public.disbursement_axis_status not null default 'none',
  requested_amount    bigint not null check (requested_amount between 0 and 9007199254740991),
  currency            text not null default 'YER' check (currency = 'YER'),
  notes               text check (notes is null or length(notes) <= 1000),
  reviewer_note       text check (reviewer_note is null or length(reviewer_note) <= 1000),
  reference_number    text unique,
  submitted_at        timestamptz,
  payload             jsonb,
  info_request        jsonb,
  decision            jsonb,
  appeal              jsonb,
  publication_consent jsonb,
  data_origin         public.data_origin not null default 'real',
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  deleted_at          timestamptz,
  -- Cross-axis invariants (contracts/axes). The derived axis can never break them.
  constraint appeal_requires_rejected check (appeal_status <> 'open' or status = 'rejected'),
  constraint disbursement_requires_approved check (
    disbursement_status = 'none' or status in ('approved', 'closed', 'suspended')
  )
);
create index applications_applicant_idx on public.assistance_applications (applicant_id);
create index applications_program_idx on public.assistance_applications (program_id);
create index applications_status_idx on public.assistance_applications (status);

-- Documents are independently queryable by fingerprint (dedup) => own table.
create table public.application_documents (
  id             uuid primary key default gen_random_uuid(),
  application_id uuid not null references public.assistance_applications (id) on delete restrict,
  kind           public.application_document_kind not null,
  file_id        text not null,
  file_name      text not null,
  mime_type      text not null,
  size_bytes     bigint not null check (size_bytes >= 0),
  sha256         text not null check (length(sha256) between 16 and 128),
  uploaded_at    timestamptz not null default now(),
  data_origin    public.data_origin not null default 'real',
  created_at     timestamptz not null default now()
);
create index application_documents_app_idx on public.application_documents (application_id);
create index application_documents_sha_idx on public.application_documents (sha256);

-- ADVISORY evaluation. scoreVisibility is 'hidden': the applicant must never
-- read a score. A JSONB column on the application would be readable by its
-- owner, so the evaluation lives in its own table with NO client grant.
create table public.eligibility_assessments (
  id             uuid primary key default gen_random_uuid(),
  application_id uuid not null unique references public.assistance_applications (id) on delete restrict,
  rule_version   text not null,
  advisory       boolean not null default true check (advisory = true),
  gate_passed    boolean not null,
  gates          jsonb not null default '[]'::jsonb,
  breakdown      jsonb not null default '[]'::jsonb,
  total_score    integer not null check (total_score between 0 and 100),
  band_id        text not null,
  flags          jsonb not null default '[]'::jsonb,
  evaluated_at   timestamptz not null,
  data_origin    public.data_origin not null default 'real',
  created_at     timestamptz not null default now()
);

-- Functions only. No client read, no client write.
create table public.dedup_fingerprints (
  id           uuid primary key default gen_random_uuid(),
  kind         public.fingerprint_kind not null,
  fingerprint  text not null,
  subject_id   uuid not null,
  first_seen_at timestamptz not null default now(),
  last_seen_at  timestamptz not null default now(),
  data_origin  public.data_origin not null default 'real',
  unique (kind, fingerprint)
);
create index dedup_fingerprints_subject_idx on public.dedup_fingerprints (subject_id);
