create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

select tests.make_user() as owner \gset
select tests.make_application(:'owner', 'approved') as app \gset

select throws_ok(
  format($f$ insert into public.disbursements (application_id, amount, maker_id, checker_id)
             values (%L, 1000, %L, %L) $f$, :'app', :'owner', :'owner'),
  '23514', null,
  'maker and checker cannot be the same person'
);

select isnt_empty(
  format($f$ insert into public.disbursements (application_id, amount, maker_id, checker_id)
             values (%L, 1000, %L, gen_random_uuid()) returning id $f$, :'app', :'owner'),
  'two different people are accepted'
);

select isnt_empty(
  format($f$ insert into public.disbursements (application_id, amount)
             values (%L, 1000) returning id $f$, :'app'),
  'both ids may be null at proposal time'
);

select * from finish();
rollback;
