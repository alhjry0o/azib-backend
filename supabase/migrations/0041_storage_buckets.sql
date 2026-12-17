-- P18a.2 — five buckets. Path MUST start with the owner's uid. Limits come from
-- the verified RULES_V1.documentLimits (images 5MB, PDF 10MB).
-- split_part is standard SQL: no dependency on an unverified storage helper.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('application-docs','application-docs', false, 10485760, array['image/jpeg','image/png','application/pdf']),
  ('partner-verification','partner-verification', false, 10485760, array['image/jpeg','image/png','application/pdf']),
  ('souk-photos','souk-photos', false, 5242880, array['image/jpeg','image/png']),
  ('cv','cv', false, 10485760, array['image/jpeg','image/png','application/pdf']),
  ('avatars-public-optional','avatars-public-optional', true, 5242880, array['image/jpeg','image/png'])
on conflict (id) do nothing;

create policy azib_owner_upload on storage.objects
  as permissive for insert to authenticated
  with check (
    bucket_id in ('application-docs','partner-verification','souk-photos','cv','avatars-public-optional')
    and split_part(name, '/', 1) = (select auth.uid())::text
  );

create policy azib_owner_read on storage.objects
  as permissive for select to authenticated
  using (
    bucket_id in ('application-docs','partner-verification','souk-photos','cv','avatars-public-optional')
    and split_part(name, '/', 1) = (select auth.uid())::text
  );

create policy azib_owner_delete on storage.objects
  as permissive for delete to authenticated
  using (
    bucket_id in ('application-docs','partner-verification','souk-photos','cv','avatars-public-optional')
    and split_part(name, '/', 1) = (select auth.uid())::text
  );

-- Public avatars only. No PII may appear in the object name (enforced by the
-- upload boundary in the app; the bucket carries no identity in its path).
create policy azib_public_avatar_read on storage.objects
as permissive for select to anon, authenticated
using (bucket_id = 'avatars-public-optional');

grant usage on schema storage to authenticated;
grant insert, select, delete on storage.objects to authenticated;
