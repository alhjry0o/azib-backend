create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

select tests.make_user() as donor \gset
select tests.as_user(:'donor', 'aal1');

select is(
  (public.create_donation_intent(null, 5000, null, false, 'key-1') ->> 'created')::boolean,
  true, 'the first call creates an intent'
);
select is(
  (public.create_donation_intent(null, 5000, null, false, 'key-1') ->> 'created')::boolean,
  false, 'a retry with the same key does NOT create a second intent'
);
select is(
  (select count(*)::int from public.donations where donor_id = :'donor'),
  1, 'exactly one row exists for the donor'
);
select throws_ok(
  $$ select public.create_donation_intent(null, 0, null, false, 'key-2') $$,
  '22023', 'INVALID_AMOUNT', 'a non-positive amount is refused'
);

select tests.as_superuser();
select * from finish();
rollback;
