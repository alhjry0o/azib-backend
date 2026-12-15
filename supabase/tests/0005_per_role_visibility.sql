create extension if not exists pgtap with schema extensions;
begin;
select plan(12);

do $$
declare
  admin uuid;
  roles text[];
  r text;
  s uuid;
  expected boolean;
  visible boolean;
begin
  admin := tests.bootstrap_admin();
  insert into public.audit_logs (actor_kind, action, target, data_origin)
  values ('system', 'test.visibility', 'test:visibility', 'demo');
  select array_agg(id::text) into roles from public.roles;
  foreach r in array roles loop
    s := tests.make_staff('Role ' || r);
    perform tests.grant_role(s, r, admin);
    expected := exists (
      select 1 from public.role_permissions
      where role_id = r and permission_id = 'audit.entry.read'
    );
    perform tests.as_staff(tests.user_of(s), 'aal2');
    select exists (select 1 from public.audit_logs) into visible;
    perform tests.as_superuser();
    execute format('select ok(%L::boolean = %L::boolean, %L)',
      expected, visible, 'audit_logs visibility matches catalog for ' || r);
  end loop;
end $$;

select * from finish();
rollback;
