create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

select is(
  (select count(*)::int from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r'),
  24,
  'public holds 13 layer-0 + 11 layer-1 tables'
);

select is(
  (select count(*)::int from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r'
     and c.relname in (
       'locations','profiles','user_roles','consents','assistance_programs',
       'assistance_applications','application_documents','eligibility_assessments',
       'dedup_fingerprints','donations','disbursements'
     )),
  11,
  'exactly eleven layer-1 tables exist in P18a.1'
);

-- No public projection exists yet, so anon must hold NOTHING (د-2).
select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'anon'),
  0,
  'anon holds zero grants while no public projection exists'
);

select * from finish();
rollback;
