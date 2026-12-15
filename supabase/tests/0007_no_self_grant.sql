create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

select tests.bootstrap_admin() as admin \gset
select tests.make_staff('Self Granter') as who \gset
select tests.make_staff('Approver') as approver \gset

select throws_ok(
  format($f$ insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, second_approver_id, reason_key)
    values (%L, 'customer_support', %L, %L, 'admin:reasons.test') $f$,
    :'who', :'who', :'approver'),
  'P0001', 'SELF_GRANT_FORBIDDEN',
  'nobody may grant a role to themselves'
);

select throws_ok(
  format($f$ insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, second_approver_id, reason_key)
    values (%L, 'super_admin', %L, %L, 'admin:reasons.test') $f$,
    :'who', :'who', :'approver'),
  'P0001', 'SELF_GRANT_FORBIDDEN',
  'self-grant is refused even for super_admin'
);

select * from finish();
rollback;
