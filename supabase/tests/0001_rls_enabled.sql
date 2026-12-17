create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

select is(
  (select count(*)::int from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  0,
  'every public table has row level security enabled'
);

-- Scoped to layer 0 BY NAME so adding layer-1 tables cannot break it (د-2).
select is(
  (select count(*)::int from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r'
     and c.relname in (
       'roles','permissions','role_permissions','staff_profiles',
       'staff_role_assignments','access_grants','sod_rules','staff_invitations',
       'login_events','audit_logs','audit_anchors','system_settings','policy_versions'
     )),
  13,
  'exactly thirteen layer-0 tables exist'
);

select * from finish();
rollback;
