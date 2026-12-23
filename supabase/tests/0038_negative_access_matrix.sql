-- P19.1 — comprehensive negative access matrix, GENERATED from the catalog.
-- Five actors: anon · authenticated owner · authenticated non-owner ·
-- staff aal2 WITH permission · staff aal2 WITHOUT permission.
-- app_role is NOT an axis: it appears in no layer-1 policy.
-- Pattern per ADR-0012: temp tables inside DO, TAP assertions at TOP LEVEL.
create extension if not exists pgtap with schema extensions;
begin;
select plan(10);

create temp table scope_tables (name text primary key) on commit drop;
-- Test-local temp objects, rolled back with the transaction. No persistent
-- grant is touched: the probe writes its findings under a SWITCHED role.
grant all on scope_tables to public;
insert into scope_tables
select c.relname::text
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r'
  and c.relname not in (
    'roles','permissions','role_permissions','staff_profiles','staff_role_assignments',
    'access_grants','sod_rules','staff_invitations','login_events','audit_logs',
    'audit_anchors','system_settings','policy_versions'
  );

select is((select count(*)::int from scope_tables), 45,
  'scope covers 43 layer-1 tables + webhook_events + edge_rate_limits');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname='public' and c.relkind='r' and not c.relrowsecurity),
  0, 'every public table still has RLS enabled');

select is(
  (select count(*)::int from information_schema.role_table_grants g
    join scope_tables s on s.name = g.table_name
   where g.table_schema='public' and g.grantee='anon'),
  0, 'anon holds zero table grants across the whole scope');

select is(
  (select count(*)::int from information_schema.column_privileges p
    join scope_tables s on s.name = p.table_name
   where p.table_schema='public' and p.grantee='anon'),
  0, 'anon holds zero column grants across the whole scope');

select is(
  (select count(*)::int from information_schema.role_table_grants g
   where g.table_schema='public' and g.grantee='authenticated'
     and g.table_name in ('eligibility_assessments','dedup_fingerprints',
                          'webhook_events','edge_rate_limits')),
  0, 'the four secret/infrastructure tables grant nothing to authenticated');

-- Fixtures for real IDOR probes (non-vacuous: rows exist).
select tests.make_user() as owner_uid \gset
select tests.make_user() as other_uid \gset
select tests.make_application(:'owner_uid') as app_id \gset
select tests.make_partner(:'owner_uid') as partner_id \gset
select tests.make_item(:'owner_uid') as item_id \gset
select tests.make_wedding(:'owner_uid') as wedding_id \gset
insert into public.profiles (user_id, display_name, data_origin)
values (:'owner_uid', 'Matrix Owner', 'demo');
insert into public.donations (donor_id, amount, data_origin) values (:'owner_uid', 5000, 'demo');
insert into public.reports (kind, target_id, reporter_id, reason_key, detail, data_origin)
values ('job', gen_random_uuid(), :'owner_uid', 'jobs:report.reason', 'matrix detail', 'demo');
select id as report_id from public.reports where reporter_id = :'owner_uid' \gset

-- souk_items_browse intentionally exposes 'available' items to ANY authenticated
-- session. The IDOR probe must therefore use a PRIVATE row of the same owner.
update public.donated_items set status = 'draft' where id = :'item_id';
select tests.bootstrap_admin() as admin_staff \gset
select tests.make_staff('No Permission Staff') as weak_staff \gset
select tests.grant_role(:'weak_staff', 'content_manager', :'admin_staff');

create temp table access_violations (kind text, detail text) on commit drop;
grant all on access_violations to public;
create temp table probe_ids (k text primary key, v uuid) on commit drop;
insert into probe_ids (k, v) values ('owner', :'owner_uid'::uuid), ('other', :'other_uid'::uuid);
grant all on probe_ids to public;
do $$
  
declare
  t text;
  v_owner uuid;
  v_other uuid;
  v_admin uuid;
  v_weak uuid;
  v_app uuid;
  v_partner uuid;
  v_item uuid;
  v_wedding uuid;
  v_report uuid;
  v_visible integer;
begin
  select user_id into v_owner from public.profiles where display_name = 'Matrix Owner';
  select id into v_app from public.assistance_applications where applicant_id = v_owner limit 1;
  select id into v_partner from public.partner_businesses where owner_id = v_owner limit 1;
  select id into v_item from public.donated_items where donor_id = v_owner limit 1;
  select id into v_wedding from public.group_weddings where organizer_id = v_owner limit 1;
  select id into v_report from public.reports where reporter_id = v_owner limit 1;
  select v into v_other from probe_ids where k = 'other';
  select tests.user_of(id) into v_admin from public.staff_profiles
   where display_name = 'Bootstrap Admin' limit 1;
  select tests.user_of(id) into v_weak from public.staff_profiles
   where display_name = 'No Permission Staff' limit 1;

  -- (1) anon must be refused by privileges on EVERY scope table, regardless of rows.
  for t in select name from scope_tables order by name loop
    begin
      perform set_config('role', 'anon', true);
      perform set_config('request.jwt.claims', '', true);
      execute format('select 1 from public.%I limit 1', t);
      insert into access_violations values ('anon-select-allowed', t);
    exception
      when insufficient_privilege then null;
      when others then
        insert into access_violations values ('anon-select-wrong-error', t || ' ' || sqlstate);
    end;
    perform set_config('role', 'postgres', true);
    perform set_config('request.jwt.claims', '', true);
    perform set_config('request.jwt.claim.sub', '', true);
  end loop;

  -- (2) IDOR: a non-owner authenticated session must see none of the owner rows.
  perform tests.as_user(v_other, 'aal1');
  execute format('select count(*) from public.assistance_applications where id = %L', v_app) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','assistance_applications'); end if;
  execute format('select count(*) from public.profiles where user_id = %L', v_owner) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','profiles'); end if;
  execute format('select count(*) from public.donations where donor_id = %L', v_owner) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','donations'); end if;
  execute format('select count(*) from public.partner_businesses where id = %L', v_partner) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','partner_businesses'); end if;
  execute format('select count(*) from public.donated_items where id = %L', v_item) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','donated_items'); end if;
  execute format('select count(*) from public.wedding_participants where group_id = %L', v_wedding) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','wedding_participants'); end if;
  execute format('select count(*) from public.reports where id = %L', v_report) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('idor','reports'); end if;
  perform tests.as_superuser();

  -- (3) staff aal2 WITHOUT the permission must not read reports.
  perform tests.as_staff(v_weak, 'aal2');
  execute format('select count(*) from public.reports where id = %L', v_report) into v_visible;
  if v_visible <> 0 then insert into access_violations values ('staff-no-permission','reports'); end if;
  perform tests.as_superuser();

  -- (4) positive control: staff aal2 WITH the permission DOES read it.
  perform tests.as_staff(v_admin, 'aal2');
  execute format('select count(*) from public.reports where id = %L', v_report) into v_visible;
  if v_visible <> 1 then insert into access_violations values ('staff-with-permission-missing','reports'); end if;
  perform tests.as_superuser();
end $$;

select is((select count(*)::int from access_violations
            where kind like 'anon-select%'), 0,
  'anon SELECT is refused with 42501 on every scope table');

select is((select count(*)::int from access_violations where kind = 'idor'), 0,
  'a non-owner authenticated session reads none of the owner rows (IDOR)');

select is((select count(*)::int from access_violations where kind = 'staff-no-permission'), 0,
  'staff at aal2 WITHOUT the permission reads no report');

select is((select count(*)::int from access_violations where kind = 'staff-with-permission-missing'), 0,
  'staff at aal2 WITH the permission does read the report (positive control)');

select is(
  (select count(*)::int from pg_publication_tables
    where pubname='supabase_realtime' and schemaname='public' and tablename='edge_rate_limits'),
  0, 'edge_rate_limits is never published to realtime');

select * from finish();
rollback;
