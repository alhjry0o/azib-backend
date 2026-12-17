-- P18a.1 — finance domain (2 tables). ONE donations table: the four-stage
-- separation is a lifecycle enforced by the machine, not a table split.

create table public.donations (
  id                uuid primary key default gen_random_uuid(),
  donor_id          uuid not null references auth.users (id) on delete restrict,
  program_id        uuid references public.assistance_programs (id) on delete restrict,
  amount            bigint not null check (amount between 1 and 9007199254740991),
  currency          text not null default 'YER' check (currency = 'YER'),
  status            public.donation_status not null default 'intent_created',
  note              text check (note is null or length(note) <= 1000),
  anonymous         boolean not null default false,
  idempotency_key   text,
  provider_reference text,
  receipt_number    text,
  verified_at       timestamptz,
  verified_by       uuid,
  data_origin       public.data_origin not null default 'real',
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  deleted_at        timestamptz
);
create unique index donations_idempotency_idx
  on public.donations (donor_id, idempotency_key) where idempotency_key is not null;
create index donations_donor_idx on public.donations (donor_id);
-- A receipt exists only once the donation is verified (ADR-0034).
create unique index donations_receipt_idx on public.donations (receipt_number)
  where receipt_number is not null;

create table public.disbursements (
  id                       uuid primary key default gen_random_uuid(),
  application_id           uuid not null references public.assistance_applications (id) on delete restrict,
  amount                   bigint not null check (amount between 1 and 9007199254740991),
  currency                 text not null default 'YER' check (currency = 'YER'),
  -- FINANCE union (7). The 5-value admin axis lives on the application.
  status                   public.finance_disbursement_status not null default 'proposed',
  provider_reference       text,
  maker_id                 uuid,
  checker_id               uuid,
  approved_at              timestamptz,
  paid_at                  timestamptz,
  beneficiary_confirmed_at timestamptz,
  rejection_reason_key     text,
  dispute_note             text check (dispute_note is null or length(dispute_note) <= 1000),
  data_origin              public.data_origin not null default 'real',
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now(),
  -- Maker and Checker must be different people when both are known.
  constraint maker_not_checker check (
    maker_id is null or checker_id is null or maker_id <> checker_id
  ),
  constraint proof_required_when_paid check (
    status not in ('paid_recorded', 'confirmed') or provider_reference is not null
  )
);
create index disbursements_application_idx on public.disbursements (application_id);
create index disbursements_status_idx on public.disbursements (status);
