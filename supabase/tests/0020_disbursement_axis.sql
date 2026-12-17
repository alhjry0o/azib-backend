create extension if not exists pgtap with schema extensions;
begin;
select plan(5);

select tests.make_user() as owner \gset
select tests.make_application(:'owner', 'approved') as app \gset

select is(
  (select disbursement_status::text from public.assistance_applications where id = :'app'),
  'none',
  'no disbursements means the axis is none'
);

insert into public.disbursements (application_id, amount, status, provider_reference)
values (:'app', 1000, 'confirmed', 'proof-1'),
       (:'app', 1000, 'proposed', null);

select is(
  (select disbursement_status::text from public.assistance_applications where id = :'app'),
  'proposed',
  'the axis reflects the LEAST advanced live row, never the most advanced'
);

insert into public.disbursements (application_id, amount, status)
values (:'app', 1000, 'rejected');
select is(
  (select disbursement_status::text from public.assistance_applications where id = :'app'),
  'proposed',
  'rejected rows are ignored entirely'
);

update public.disbursements set status = 'disputed'
where application_id = :'app' and status = 'proposed';
select is(
  (select disbursement_status::text from public.assistance_applications where id = :'app'),
  'approved',
  'a dispute lowers the axis to approved (declared lossy projection)'
);

-- Atomic recompute on delete: same transaction, no manual sync call.
delete from public.disbursements where application_id = :'app';
select is(
  (select disbursement_status::text from public.assistance_applications where id = :'app'),
  'none',
  'deleting every disbursement recomputes the axis atomically'
);

select * from finish();
rollback;
