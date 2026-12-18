create extension if not exists pgtap with schema extensions;
begin;
select plan(5);

select tests.make_user() as owner \gset
select tests.make_user() as stranger \gset
select tests.make_application(:'owner', 'approved') as app \gset

insert into public.disbursements (application_id, amount, status, provider_reference)
values (:'app', 1000, 'paid_recorded', 'proof-1');
select id as disbursement from public.disbursements where application_id = :'app' \gset

select tests.as_user(:'stranger', 'aal1');
select throws_ok(
  format($f$ select public.confirm_disbursement_received(%L::uuid, 'confirmed', null) $f$, :'disbursement'),
  '42501', 'NOT_BENEFICIARY', 'a non-beneficiary cannot confirm'
);

select tests.as_user(:'owner', 'aal1');
select is(
  (public.confirm_disbursement_received(:'disbursement'::uuid, 'confirmed', null) ->> 'status'),
  'confirmed', 'the beneficiary confirms receipt'
);
select is(
  (select disbursement_status::text from public.assistance_applications where id = :'app'),
  'confirmed', 'the application axis is derived in the SAME transaction (#125)'
);
select throws_ok(
  format($f$ select public.confirm_disbursement_received(%L::uuid, 'disputed', 'late') $f$, :'disbursement'),
  '22023', 'INVALID_TRANSITION', 'a confirmed row cannot be disputed again'
);
select throws_ok(
  format($f$ select public.confirm_disbursement_received(%L::uuid, 'approved', null) $f$, :'disbursement'),
  '22023', 'INVALID_OUTCOME', 'only confirmed/disputed are accepted outcomes'
);

select tests.as_superuser();
select * from finish();
rollback;
