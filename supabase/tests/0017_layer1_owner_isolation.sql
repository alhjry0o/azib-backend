create extension if not exists pgtap with schema extensions;
begin;
select plan(7);

select tests.make_user() as owner \gset
select tests.make_user() as stranger \gset
select tests.make_application(:'owner') as app \gset
select tests.make_application(:'stranger') as other_app \gset

insert into public.profiles (user_id, display_name) values (:'owner', 'Owner');
insert into public.profiles (user_id, display_name) values (:'stranger', 'Stranger');
insert into public.eligibility_assessments
  (application_id, rule_version, gate_passed, total_score, band_id, evaluated_at)
values (:'app', 'eligibility-v1', true, 70, 'partial', now());
insert into public.dedup_fingerprints (kind, fingerprint, subject_id)
values ('identity', repeat('a', 64), :'owner');

-- AAL1 owner reads its own row: layer 1 imposes no aal2 (د-1).
select tests.as_user(:'owner', 'aal1');
select isnt_empty(
  format($f$ select * from public.assistance_applications where id = %L $f$, :'app'),
  'an aal1 owner reads its own application'
);
select is_empty(
  format($f$ select * from public.assistance_applications where id = %L $f$, :'other_app'),
  'the same owner cannot read another user application'
);
select isnt_empty(
  $$ select * from public.profiles where display_name = 'Owner' $$,
  'an aal1 owner reads its own profile'
);
select is_empty(
  $$ select * from public.profiles where display_name = 'Stranger' $$,
  'the same owner cannot read another user profile'
);

-- A staff-only path stays unusable at aal1: has_permission checks aal2 itself.
select is(
  private.has_permission('assist.application.read'),
  false,
  'a layer-1 session cannot use a staff policy path'
);

select is_empty(
  $$ select * from public.eligibility_assessments $$,
  'the advisory evaluation is never readable by the applicant'
);
select is_empty(
  $$ select * from public.dedup_fingerprints $$,
  'dedup fingerprints are never readable by a client'
);

select tests.as_superuser();
select * from finish();
rollback;
