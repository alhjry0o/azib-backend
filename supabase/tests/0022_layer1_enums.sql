create extension if not exists pgtap with schema extensions;
begin;
select plan(10);

-- Literal arrays copied from azib-contracts v0.1.0. Never invented.
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.application_status)) e),
  (select array_agg(x order by x) from unnest(array[
    'draft','submitted','under_review','info_required','committee_review','approved',
    'rejected','waitlisted','suspended','withdrawn','closed']) x),
  'application_status matches APPLICATION_STATUSES (11)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.appeal_status)) e),
  (select array_agg(x order by x) from unnest(array['none','open','resolved']) x),
  'appeal_status matches APPEAL_STATUSES (3)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.disbursement_axis_status)) e),
  (select array_agg(x order by x) from unnest(array['none','proposed','approved','paid_recorded','confirmed']) x),
  'disbursement_axis_status matches the ADMIN projection (5)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.finance_disbursement_status)) e),
  (select array_agg(x order by x) from unnest(array[
    'pending','proposed','approved','paid_recorded','confirmed','disputed','rejected']) x),
  'finance_disbursement_status matches the FINANCE union (7)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.donation_status)) e),
  (select array_agg(x order by x) from unnest(array[
    'pending','confirmed','declined','intent_created','provider_pending',
    'provider_confirmed','verified','cancelled']) x),
  'donation_status matches DonationStatusSchema (8)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.program_status)) e),
  (select array_agg(x order by x) from unnest(array['draft','open','closed','archived']) x),
  'program_status matches ProgramStatusSchema (4)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.program_kind)) e),
  (select array_agg(x order by x) from unnest(array[
    'grant','partial','qard_hasan','in_kind','donor_contribution']) x),
  'program_kind matches ProgramKindSchema (5)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.profile_gender)) e),
  (select array_agg(x order by x) from unnest(array['male','female','unspecified']) x),
  'profile_gender matches ProfileGenderSchema (3)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.marital_status)) e),
  (select array_agg(x order by x) from unnest(array['single','engaged','married','divorced','widowed']) x),
  'marital_status matches MaritalStatusSchema (5)'
);
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.application_document_kind)) e),
  (select array_agg(x order by x) from unnest(array['identity','income_proof','engagement_proof','other']) x),
  'application_document_kind matches ApplicationDocumentKindSchema (4)'
);

select * from finish();
rollback;
