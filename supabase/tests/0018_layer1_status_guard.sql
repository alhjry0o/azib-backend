create extension if not exists pgtap with schema extensions;
begin;
select plan(6);

select tests.make_user() as owner \gset
select tests.make_application(:'owner') as app \gset
insert into public.donations (donor_id, amount) values (:'owner', 5000);
select id as donation from public.donations where donor_id = :'owner' \gset

select tests.as_user(:'owner', 'aal1');

select throws_ok(
  format($f$ update public.assistance_applications set status = 'approved' where id = %L $f$, :'app'),
  '42501', null,
  'a client cannot write the application status directly'
);
select throws_ok(
  format($f$ update public.assistance_applications set appeal_status = 'open' where id = %L $f$, :'app'),
  '42501', null,
  'a client cannot write the appeal axis directly'
);
select throws_ok(
  format($f$ update public.assistance_applications set disbursement_status = 'confirmed' where id = %L $f$, :'app'),
  '42501', null,
  'a client cannot write the derived disbursement axis'
);

-- A permitted write is proven with RETURNING, never with lives_ok.
select isnt_empty(
  format($f$ update public.assistance_applications set notes = 'updated' where id = %L returning id $f$, :'app'),
  'an owner-editable column update actually writes a row'
);

select isnt_empty(
  format($f$ update public.donations set status = 'cancelled' where id = %L returning id $f$, :'donation'),
  'the donor may cancel an intent'
);

select throws_ok(
  format($f$ update public.donations set status = 'verified' where id = %L $f$, :'donation'),
  'P0001', 'CLIENT_WRITE_FORBIDDEN',
  'the donor cannot skip stages to verified'
);

select tests.as_superuser();
select * from finish();
rollback;
