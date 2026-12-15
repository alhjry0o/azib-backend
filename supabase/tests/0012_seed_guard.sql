create extension if not exists pgtap with schema extensions;
begin;
select plan(3);
-- The fail-closed refusal itself is proven by db-tests.yml (negative reset).
-- Here we verify the explicit CI bootstrap is present and non-production.
select is(
  (select value ->> 'is_production' from public.system_settings where key = 'environment'),
  'false',
  'the explicit CI bootstrap is non-production'
);
select is(
  (select value ->> 'allow_seed' from public.system_settings where key = 'environment'),
  'true',
  'the explicit CI bootstrap allows seeding'
);
select is(
  (select count(*)::int from public.system_settings where key = 'staff_invitation'),
  1,
  'the invitation TTL policy is present after migration 0014'
);
select * from finish();
rollback;
