create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

select tests.bootstrap_admin() as admin \gset
select tests.as_staff(tests.user_of(:'admin'), 'aal1');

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
