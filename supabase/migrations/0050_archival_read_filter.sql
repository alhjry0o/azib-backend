-- P18b fix — 0023 grants UPDATE(deleted_at) on these three tables, so client
-- archival is the intended path. But 0022 put `deleted_at is null` inside the
-- SELECT policy, and Postgres applies that expression to the NEW row of an
-- UPDATE as well => archiving raised 42501 ("new row violates ...").
--
-- Ownership stays in the policy. Archive visibility moves to the READ QUERY,
-- exactly as already done for partners/offers/souk/jobs in P18b.2.
-- This is a NEW migration; 0022 is never edited (ADR-0013).

drop policy if exists profiles_owner_read on public.profiles;
create policy profiles_owner_read on public.profiles
as permissive for select to authenticated
using (user_id = (select auth.uid()));

drop policy if exists applications_owner_read on public.assistance_applications;
create policy applications_owner_read on public.assistance_applications
as permissive for select to authenticated
using (applicant_id = (select auth.uid()));

drop policy if exists donations_owner_read on public.donations;
create policy donations_owner_read on public.donations
as permissive for select to authenticated
using (donor_id = (select auth.uid()));
