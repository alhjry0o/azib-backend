create extension if not exists pgtap with schema extensions;
begin;
select plan(12);

-- Computation happens in the DO block; ASSERTIONS MUST BE TOP-LEVEL.
-- ok() called via EXECUTE inside plpgsql has its result discarded, so it
-- emits no TAP line at all (that is why the previous version ran 0 tests).
create temp table visibility_probe (
  role_id  text primary key,
  expected boolean not null,
  visible  boolean not null
) on commit drop;

do $$
declare
  admin      uuid;
  r          record;
  s          uuid;
  v_expected boolean;
  v_visible  boolean;
begin
  admin := tests.bootstrap_admin();

  -- A row must exist, otherwise every role trivially "sees nothing".
  insert into public.audit_logs (actor_kind, action, target, data_origin)
  values ('system', 'test.visibility', 'test:visibility', 'demo');

  for r in select id from public.roles order by id loop
    s := tests.make_staff('Role ' || r.id);
    perform tests.grant_role(s, r.id, admin);

    v_expected := exists (
      select 1 from public.role_permissions
      where role_id = r.id and permission_id = 'audit.entry.read'
    );

    perform tests.as_staff(tests.user_of(s), 'aal2');
    select exists (select 1 from public.audit_logs) into v_visible;
    perform tests.as_superuser();

    insert into visibility_probe (role_id, expected, visible)
    values (r.id, v_expected, v_visible);
  end loop;
end $$;

-- 12 rows ⇒ 12 TAP assertions, one per default role.
select ok(
  expected = visible,
  'audit_logs visibility matches catalog for ' || role_id
)
from visibility_probe
order by role_id;

select * from finish();
rollback;
