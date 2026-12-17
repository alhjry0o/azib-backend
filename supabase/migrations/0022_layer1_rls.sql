-- P18a.1 — owner-scoped RLS. NO aal2 requirement on layer 1: app users sign in
-- with email/password and hold aal1. Any staff path goes through
-- private.has_permission, which checks aal2 internally (layer 0, ADR-0004).
--
-- No FORCE anywhere: owner policies never call a helper that reads the same
-- table, and the axis function is SECURITY DEFINER (AD09 ADR-0006 pattern).

do $$
declare
  t text;
  tables text[] := array[
    'locations', 'profiles', 'user_roles', 'consents',
    'assistance_programs', 'assistance_applications', 'application_documents',
    'eligibility_assessments', 'dedup_fingerprints', 'donations', 'disbursements'
  ];
begin
  foreach t in array tables loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end;
$$;

-- Reference data: readable by any signed-in session. anon reaches it later
-- through a public projection only (P18a.2).
create policy locations_read on public.locations
  as permissive for select to authenticated using (true);

create policy profiles_owner_read on public.profiles
  as permissive for select to authenticated
  using (user_id = (select auth.uid()) and deleted_at is null);
create policy profiles_owner_insert on public.profiles
  as permissive for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy profiles_owner_update on public.profiles
  as permissive for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy user_roles_owner_read on public.user_roles
  as permissive for select to authenticated
  using (user_id = (select auth.uid()));

create policy consents_owner_read on public.consents
  as permissive for select to authenticated
  using (user_id = (select auth.uid()));
create policy consents_owner_insert on public.consents
  as permissive for insert to authenticated
  with check (user_id = (select auth.uid()));
-- Revocation is a timestamp, not a status transition => owner may write it.
create policy consents_owner_update on public.consents
  as permissive for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy programs_read on public.assistance_programs
  as permissive for select to authenticated
  using (deleted_at is null);

create policy applications_owner_read on public.assistance_applications
  as permissive for select to authenticated
  using (applicant_id = (select auth.uid()) and deleted_at is null);
create policy applications_owner_insert on public.assistance_applications
as permissive for insert to authenticated
with check (
  applicant_id = (select auth.uid())
  and status = 'draft'
  and appeal_status = 'none'
  and disbursement_status = 'none'
);
create policy applications_owner_update on public.assistance_applications
  as permissive for update to authenticated
  using (applicant_id = (select auth.uid()))
  with check (applicant_id = (select auth.uid()));

-- Child rows inherit ownership through the parent. The parent policy is a
-- plain uid comparison, so this subquery can never recurse.
create policy documents_owner_read on public.application_documents
  as permissive for select to authenticated
  using (
    exists (
      select 1 from public.assistance_applications a
      where a.id = application_id and a.applicant_id = (select auth.uid())
    )
  );
create policy documents_owner_insert on public.application_documents
  as permissive for insert to authenticated
  with check (
    exists (
      select 1 from public.assistance_applications a
      where a.id = application_id and a.applicant_id = (select auth.uid())
    )
  );

create policy donations_owner_read on public.donations
  as permissive for select to authenticated
  using (donor_id = (select auth.uid()) and deleted_at is null);
create policy donations_owner_insert on public.donations
  as permissive for insert to authenticated
  with check (
  donor_id = (select auth.uid())
  and status = 'intent_created'
  and verified_at is null
  and verified_by is null
  and receipt_number is null
  and provider_reference is null
);
create policy donations_owner_update on public.donations
  as permissive for update to authenticated
  using (donor_id = (select auth.uid()))
  with check (donor_id = (select auth.uid()));

create policy disbursements_owner_read on public.disbursements
  as permissive for select to authenticated
  using (
    exists (
      select 1 from public.assistance_applications a
      where a.id = application_id and a.applicant_id = (select auth.uid())
    )
  );

-- eligibility_assessments and dedup_fingerprints: RLS enabled with NO
-- permissive policy for authenticated => deny by default. Functions only.
