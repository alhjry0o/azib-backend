create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

select tests.bootstrap_admin() as admin \gset
select tests.as_staff(tests.user_of(:'admin'), 'aal2');

-- The decisive test: reading staff_role_assignments as a staff role must
-- COMPLETE. FORCE RLS here would recurse through the policy helper (42P17).
select lives_ok(
  $$ select count(*) from public.staff_role_assignments $$,
  'reading staff_role_assignments as staff completes without 42P17'
);

select isnt_empty(
  $$ select * from public.my_role_assignments $$,
  'the caller-scoped view returns the caller own assignments'
);

select tests.as_superuser();
select * from finish();
rollback;
