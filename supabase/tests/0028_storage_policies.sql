create extension if not exists pgtap with schema extensions;
begin;
select plan(5);

select is((select count(*)::int from storage.buckets
  where id in ('application-docs','partner-verification','souk-photos','cv','avatars-public-optional')),
  5, 'all five buckets exist — cv and avatars are NOT dropped');

select is((select public from storage.buckets where id='avatars-public-optional'), true,
  'avatars bucket is public');
select is((select count(*)::int from storage.buckets
  where id in ('application-docs','partner-verification','souk-photos','cv') and public),
  0, 'the four sensitive buckets are private');

select tests.make_user() as owner \gset
select tests.make_user() as stranger \gset
select tests.as_user(:'owner','aal1');

select isnt_empty(format($f$
  insert into storage.objects (bucket_id, name, owner, metadata)
  values ('cv', %L, %L, '{}'::jsonb) returning id $f$,
  :'owner' || '/cv.pdf', :'owner'),
  'the owner may upload under its own uid prefix');

select throws_ok(format($f$
  insert into storage.objects (bucket_id, name, owner, metadata)
  values ('cv', %L, %L, '{}'::jsonb) $f$,
  :'stranger' || '/cv.pdf', :'owner'),
  '42501', null, 'a path outside the caller uid prefix is refused');

select tests.as_superuser();
select * from finish();
rollback;
