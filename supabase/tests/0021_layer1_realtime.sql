create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

select is(
  (select count(*)::int from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public'
      and tablename in (
        'locations','profiles','user_roles','consents','assistance_programs',
        'assistance_applications','application_documents','donations','disbursements'
      )),
  9,
  'every non-secret layer-1 table is a member of supabase_realtime'
);

select is(
  (select count(*)::int from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public'
      and tablename in ('eligibility_assessments','dedup_fingerprints')),
  0,
  'secret tables are never published to realtime'
);

select * from finish();
rollback;
