create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

select tests.bootstrap_admin() as admin \gset
select tests.make_staff('Target') as target \gset
select tests.make_staff('Other Approver') as other \gset

-- Two-person rule: a privileged grant without a second approver is refused.
select throws_ok(
  format($f$ insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, reason_key)
    values (%L, 'finance_officer', %L, 'admin:reasons.test') $f$,
    :'target', :'admin'),
  'P0001', 'TWO_PERSON_REQUIRED',
  'a privileged grant without a second approver is refused'
);

-- The second approver may not be the grantor.
select throws_ok(
  format($f$ insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, second_approver_id, reason_key)
    values (%L, 'finance_officer', %L, %L, 'admin:reasons.test') $f$,
    :'target', :'admin', :'admin'),
  'P0001', 'TWO_PERSON_REQUIRED',
  'the grantor cannot also be the second approver'
);

-- Auditor exclusivity against a live executive role.
select tests.grant_role(:'target', 'finance_officer', :'admin');
select throws_ok(
  format($f$ insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, second_approver_id, reason_key)
    values (%L, 'auditor', %L, %L, 'admin:reasons.test') $f$,
    :'target', :'admin', :'other'),
  'P0001', 'AUDITOR_ROLE_CONFLICT',
  'auditor may not coexist with a live executive role'
);

-- No bypass: super_admin as grantor is still subject to every rule above.
select throws_ok(
  format($f$ insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, second_approver_id, reason_key)
    values (%L, 'auditor', %L, %L, 'admin:reasons.test') $f$,
    :'target', :'admin', :'other'),
  'P0001', 'AUDITOR_ROLE_CONFLICT',
  'super_admin grants no bypass'
);

select * from finish();
rollback;
