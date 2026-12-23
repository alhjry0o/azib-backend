create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

select is(
  (select count(*)::int from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r'),
  58,
  'public holds 13 layer-0 + 43 layer-1 + webhook_events + edge_rate_limits'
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
  'the eleven P18a.1 layer-1 tables are intact'
);

select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'anon'
      and table_name not in ('public_offers','public_programs','public_articles',
                             'public_weddings','public_impact')),
  0,
  'anon reaches no base table'
);

select * from finish();
rollback;
