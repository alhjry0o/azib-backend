-- P18a.1 — layer-1 pgTAP harness. Created OUTSIDE the test transaction so the
-- later files can use it (AD09 ADR-0012). Local test stack only.
create extension if not exists pgtap with schema extensions;
create schema if not exists tests;

create or replace function tests.make_user()
returns uuid language plpgsql as $$
declare u uuid;
begin
  insert into auth.users (id, email)
  values (gen_random_uuid(), 'app-' || gen_random_uuid()::text || '@example.invalid')
  returning id into u;
  return u;
end $$;

-- App users hold aal1 (email/password). No aal2 is required on layer 1.
create or replace function tests.as_user(p_user_id uuid, p_aal text default 'aal1')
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

create or replace function tests.make_program()
returns uuid language plpgsql as $$
declare p uuid;
begin
  insert into public.assistance_programs (name_key, description_key, status, min_amount, max_amount)
  values ('assistance:programs.demo', 'assistance:programs.demoDesc', 'open', 1, 1000000)
  returning id into p;
  return p;
end $$;

create or replace function tests.make_application(p_user uuid, p_status public.application_status default 'draft')
returns uuid language plpgsql as $$
declare a uuid; p uuid;
begin
  p := tests.make_program();
  insert into public.assistance_applications (applicant_id, program_id, status, requested_amount)
  values (p_user, p, p_status, 100000)
  returning id into a;
  return a;
end $$;

grant usage on schema tests to authenticated, service_role;
grant execute on all functions in schema tests to authenticated, service_role;

begin;
select plan(1);
select ok(true, 'layer-1 pgTAP harness is available');
select * from finish();
rollback;
