-- P19.1 — no client may UPDATE a workflow status directly.
-- `set status = status where false` triggers the COLUMN privilege check before
-- any row matching and needs no enum literal, so the probe is non-vacuous on
-- every table without fixtures.
-- DECLARED EXCEPTIONS: donations.status and wedding_invitations.status ARE granted.
create extension if not exists pgtap with schema extensions;
begin;
select plan(6);

create temp table status_tables (name text primary key) on commit drop;
grant all on status_tables to public;
insert into status_tables
select c.relname::text
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
join information_schema.columns col
  on col.table_schema = n.nspname and col.table_name = c.relname and col.column_name = 'status'
where n.nspname='public' and c.relkind='r'
  and c.relname not in (
    'roles','permissions','role_permissions','staff_profiles','staff_role_assignments',
    'access_grants','sod_rules','staff_invitations','login_events','audit_logs',
    'audit_anchors','system_settings','policy_versions'
  );

create temp table granted_status (name text primary key) on commit drop;
grant all on granted_status to public;
insert into granted_status values ('donations'), ('wedding_invitations');

select ok((select count(*)::int from status_tables) > 0,
  'the probe discovered at least one status-bearing table (non-vacuous)');

select tests.make_user() as owner_uid \gset
select tests.make_user() as other_uid \gset
select tests.bootstrap_admin() as admin_staff \gset
select tests.make_staff('Weak Status Staff') as weak_staff \gset
select tests.grant_role(:'weak_staff', 'content_manager', :'admin_staff');

create temp table status_violations (actor text, tbl text, outcome text) on commit drop;
grant all on status_violations to public;
-- psql does NOT interpolate :vars inside dollar-quoted bodies, so the ids are
-- handed to PL/pgSQL through a temp table instead.
create temp table probe_ids (k text primary key, v uuid) on commit drop;
insert into probe_ids (k, v) values ('owner', :'owner_uid'::uuid), ('other', :'other_uid'::uuid);
do $$
  
declare
  t text;
  v_owner uuid;
  v_other uuid;
  v_weak uuid;
  v_actor text;
  v_uid uuid;
  i integer;
begin
  select v into v_owner from probe_ids where k = 'owner';
  select v into v_other from probe_ids where k = 'other';

  select tests.user_of(id) into v_weak from public.staff_profiles
   where display_name = 'Weak Status Staff' limit 1;

  for i in 1..4 loop
    v_actor := case i when 1 then 'anon' when 2 then 'owner' when 3 then 'non-owner' else 'staff-weak' end;
    for t in select name from status_tables order by name loop
      begin
        if v_actor = 'anon' then
          perform set_config('role', 'anon', true);
          perform set_config('request.jwt.claims', '', true);
        elsif v_actor = 'owner' then
          perform tests.as_user(v_owner, 'aal1');
        elsif v_actor = 'non-owner' then
          perform tests.as_user(v_other, 'aal1');
        else
          perform tests.as_staff(v_weak, 'aal2');
        end if;
        execute format('update public.%I set status = status where false', t);
        -- anon must NEVER succeed; the two granted tables may succeed for others.
        if v_actor = 'anon' or not exists (select 1 from granted_status g where g.name = t) then
          insert into status_violations values (v_actor, t, 'unexpected-success');
        end if;
      exception
        when insufficient_privilege then null;
        when others then
          insert into status_violations values (v_actor, t, 'wrong-error-' || sqlstate);
      end;
      perform tests.as_superuser();
    end loop;
  end loop;
end $$;

select is((select count(*)::int from status_violations where actor='anon'), 0,
  'anon can never UPDATE a status column');

select is((select count(*)::int from status_violations where actor='owner'), 0,
  'the row OWNER cannot UPDATE a protected status column');

select is((select count(*)::int from status_violations where actor='non-owner'), 0,
  'a non-owner cannot UPDATE a protected status column');

select is((select count(*)::int from status_violations where actor='staff-weak'), 0,
  'staff at aal2 without the permission cannot UPDATE a protected status column');

-- Positive control on the two declared exceptions: grants exist, RLS filters rows.
create temp table granted_probe (tbl text, ok boolean) on commit drop;
grant all on granted_probe to public;
do $$
declare t text;
begin
  for t in select name from granted_status order by name loop
    begin
      perform tests.as_user((select v from probe_ids where k = 'other'), 'aal1');
      execute format('update public.%I set status = status where false', t);
      insert into granted_probe values (t, true);
    exception when others then
      insert into granted_probe values (t, false);
    end;
    perform tests.as_superuser();
  end loop;
end $$;

select is((select count(*)::int from granted_probe where ok), 2,
  'donations and wedding_invitations DO grant status (declared exceptions)');

select * from finish();
rollback;
