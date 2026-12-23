-- P19.1 — closes #145: 0050 had NO pgTAP test.
-- It proves BOTH halves honestly:
--   (a) archiving no longer raises 42501 (the bug 0050 fixed), and
--   (b) an archived row REMAINS readable by its owner at the RLS level —
--       hiding it is an ADAPTER read narrowing, NOT a security control (B28).
create extension if not exists pgtap with schema extensions;
begin;
select plan(7);

select tests.make_user() as owner_uid \gset
select tests.make_user() as other_uid \gset
select tests.make_application(:'owner_uid') as app_id \gset
insert into public.profiles (user_id, display_name, data_origin)
values (:'owner_uid', 'Archival Owner', 'demo');
select id as profile_id from public.profiles where user_id = :'owner_uid' \gset
insert into public.donations (donor_id, amount, data_origin) values (:'owner_uid', 7000, 'demo');
select id as donation_id from public.donations where donor_id = :'owner_uid' \gset

select tests.as_user(:'owner_uid', 'aal1');

select lives_ok(
  format($f$ update public.assistance_applications set deleted_at = now() where id = %L $f$, :'app_id'),
  '0050: the owner CAN archive an application (no 42501 on the new row)');

select isnt_empty(
  format($f$ select * from public.assistance_applications where id = %L $f$, :'app_id'),
  'DECLARED SEMANTICS: the archived application is still visible to its OWNER at RLS level');

select lives_ok(
  format($f$ update public.profiles set deleted_at = now() where id = %L $f$, :'profile_id'),
  '0050: the owner CAN archive a profile');

select isnt_empty(
  format($f$ select * from public.profiles where id = %L $f$, :'profile_id'),
  'DECLARED SEMANTICS: the archived profile is still visible to its OWNER at RLS level');

select lives_ok(
  format($f$ update public.donations set deleted_at = now() where id = %L $f$, :'donation_id'),
  '0050: the owner CAN archive a donation');

select tests.as_user(:'other_uid', 'aal1');
select is_empty(
  format($f$ select * from public.assistance_applications where id = %L $f$, :'app_id'),
  'a non-owner never sees the archived application');
select is_empty(
  format($f$ select * from public.donations where id = %L $f$, :'donation_id'),
  'a non-owner never sees the archived donation');

select tests.as_superuser();
select * from finish();
rollback;
