create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

select tests.bootstrap_admin() as admin \gset
-- Resolve the auth user id WHILE STILL SUPERUSER: under aal1 the RESTRICTIVE
-- policy hides staff_profiles, so user_of() would return NULL.
select tests.user_of(:'admin') as admin_user \gset
select tests.as_staff(:'admin_user', 'aal1');

select is_empty(
  $$ select * from public.staff_role_assignments $$,
  'aal1 sees no assignments even for a super_admin session'
);

select is_empty(
  $$ select * from public.my_permissions $$,
  'aal1 resolves no permissions'
);

select tests.as_staff(tests.user_of(:'admin'), 'aal2');
select isnt_empty(
  $$ select * from public.my_permissions $$,
  'the same session at aal2 does resolve permissions'
);

select tests.as_superuser();
select * from finish();
rollback;
