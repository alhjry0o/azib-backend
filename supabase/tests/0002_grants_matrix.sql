create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

-- anon may read the five public projections ONLY — never a base table.
select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'anon'
      and table_name not in ('public_offers','public_programs','public_articles',
                             'public_weddings','public_impact')),
  0,
  'anon holds grants ONLY on the five public projections'
);

select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'authenticated'
      and table_name = 'audit_logs' and privilege_type in ('UPDATE','DELETE','TRUNCATE')),
  0,
  'authenticated cannot UPDATE/DELETE/TRUNCATE audit_logs'
);

select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'service_role'
      and table_name in ('audit_logs','audit_anchors')
      and privilege_type in ('UPDATE','DELETE','TRUNCATE')),
  0,
  'even service_role cannot rewrite the audit trail'
);

select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'authenticated'
      and table_name = 'staff_profiles' and privilege_type <> 'SELECT'),
  0,
  'staff_profiles is SELECT-only for authenticated'
);

select * from finish();
rollback;
