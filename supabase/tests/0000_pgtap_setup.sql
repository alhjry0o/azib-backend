-- AD09.3 — pgTAP bootstrap. Extension + helpers are created OUTSIDE the test
-- transaction so later files can use them. Local test stack only.
create extension if not exists pgtap with schema extensions;
create schema if not exists tests;

-- Identity switch. auth.uid() reads request.jwt.claim.sub; auth.jwt() reads the
-- WHOLE claims JSON, so both GUCs are set (declared risk if Supabase changes).
create or replace function tests.as_staff(p_user_id uuid, p_aal text default 'aal2')
returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_user_id, 'aal', p_aal, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', p_user_id::text, true);
end $$;

create or replace function tests.as_superuser()
returns void language plpgsql as $$
begin
  perform set_config('role', 'postgres', true);
  perform set_config('request.jwt.claims', '', true);
  perform set_config('request.jwt.claim.sub', '', true);
end $$;

create or replace function tests.make_staff(p_display text default 'Test Staff')
returns uuid language plpgsql as $$
declare u uuid; s uuid;
begin
  insert into auth.users (id, email)
  values (gen_random_uuid(), 'test-' || gen_random_uuid()::text || '@example.invalid')
  returning id into u;
  insert into public.staff_profiles (user_id, display_name, status, data_origin)
  values (u, p_display, 'active', 'demo')
  returning id into s;
  return s;
end $$;

create or replace function tests.user_of(p_staff uuid)
returns uuid language sql as $$
  select user_id from public.staff_profiles where id = p_staff;
$$;

-- Three distinct staff so a privileged grant satisfies the two-person rule.
create or replace function tests.bootstrap_admin()
returns uuid language plpgsql as $$
declare a uuid; b uuid; c uuid;
begin
  a := tests.make_staff('Bootstrap Admin');
  b := tests.make_staff('Grantor');
  c := tests.make_staff('Second Approver');
  insert into public.staff_role_assignments
    (staff_id, role_id, granted_by, second_approver_id, reason_key)
  values (a, 'super_admin', b, c, 'admin:reasons.bootstrap');
  return a;
end $$;

create or replace function tests.grant_role(p_staff uuid, p_role text, p_grantor uuid)
returns uuid language plpgsql as $$
declare third uuid; aid uuid;
begin
  third := tests.make_staff('Approver');
  insert into public.staff_role_assignments
    (staff_id, role_id, granted_by, second_approver_id, reason_key)
  values (p_staff, p_role, p_grantor, third, 'admin:reasons.test')
  returning id into aid;
  return aid;
end $$;

grant usage on schema tests to authenticated, service_role;
grant execute on all functions in schema tests to authenticated, service_role;

begin;
select plan(1);
select ok(true, 'pgTAP extension and test helpers are available');
select * from finish();
rollback;
