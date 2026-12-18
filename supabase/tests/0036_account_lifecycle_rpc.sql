create extension if not exists pgtap with schema extensions;
begin;
select plan(6);

select tests.make_user() as owner \gset
select tests.make_user() as other \gset
select tests.make_application(:'owner') as app \gset
insert into public.profiles (user_id, display_name, phone, data_origin)
values (:'owner','Real Name','777000000','real');
insert into public.profiles (user_id, display_name, data_origin) values (:'other','Other Person','real');
insert into public.budget_plans (owner_id, name, data_origin) values (:'owner','My Plan','real');
insert into public.user_roles (user_id, role, data_origin) values (:'owner','applicant','real');

select tests.as_user(:'owner', 'aal1');

select is(
  (public.export_my_data() -> 'profile' ->> 'displayName'),
  'Real Name', 'the export carries the caller own profile'
);
select ok(
  (public.export_my_data()::text not like '%Other Person%'),
  'the export never discloses another party'
);

select is(
  (public.request_account_deletion() ->> 'hardDelete')::boolean,
  false, 'deletion is archival, never a hard delete'
);
select is(
  (public.request_account_deletion() ->> 'retentionDays'),
  null, 'no retention window is invented'
);

select tests.as_superuser();
select is(
  (select display_name from public.profiles where user_id = :'owner'),
  'deleted-user', 'the profile is de-identified, and the row is kept'
);
select is(
  (select count(*)::int from public.user_roles where user_id = :'owner' and revoked_at is null),
  0, 'every application role is revoked'
);

select * from finish();
rollback;
