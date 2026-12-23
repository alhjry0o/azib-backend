-- P19.1 — storage path isolation for all five buckets (0041 policies).
create extension if not exists pgtap with schema extensions;
begin;
select plan(6);

select tests.make_user() as owner_uid \gset
select tests.make_user() as other_uid \gset

select tests.as_user(:'owner_uid', 'aal1');
select isnt_empty(
  format($f$ insert into storage.objects (bucket_id, name, owner, metadata)
             values ('cv', %L, %L, '{}'::jsonb) returning id $f$,
         :'owner_uid' || '/own.pdf', :'owner_uid'),
  'the owner may upload under its own uid prefix');
select tests.as_superuser();

select tests.as_user(:'owner_uid', 'aal1');
select throws_ok(
  format($f$ insert into storage.objects (bucket_id, name, owner, metadata)
             values ('cv', %L, %L, '{}'::jsonb) $f$,
         :'other_uid' || '/steal.pdf', :'owner_uid'),
  '42501', null, 'a path outside the caller uid prefix is refused');
select tests.as_superuser();

select tests.as_user(:'other_uid', 'aal1');
select throws_ok(
  format($f$ insert into storage.objects (bucket_id, name, owner, metadata)
             values ('application-docs', %L, %L, '{}'::jsonb) $f$,
         :'owner_uid' || '/steal.pdf', :'other_uid'),
  '42501', null, 'an authenticated non-owner cannot write into another owner prefix');
select tests.as_superuser();

-- anon: no upload, no private read, public avatars readable.
do $$
begin
  perform set_config('role', 'anon', true);
  perform set_config('request.jwt.claims', '', true);
end $$;

select throws_ok(
  format($f$ insert into storage.objects (bucket_id, name, owner, metadata)
             values ('cv', %L, %L, '{}'::jsonb) $f$,
         :'owner_uid' || '/anon.pdf', :'owner_uid'),
  '42501', null, 'anon cannot upload to a private bucket');

select is_empty(
  format($f$ select * from storage.objects where bucket_id='cv' and name = %L $f$,
         :'owner_uid' || '/own.pdf'),
  'anon reads no object from a private bucket');
-- anon holds no USAGE on schema tests, so restore the role inline. The SESSION
-- user is still postgres, which is what makes SET ROLE back to postgres legal.
select set_config('role', 'postgres', true);
select set_config('request.jwt.claims', '', true);
select set_config('request.jwt.claim.sub', '', true);

select tests.as_user(:'owner_uid', 'aal1');
insert into storage.objects (bucket_id, name, owner, metadata)
values ('avatars-public-optional', :'owner_uid' || '/a.png', :'owner_uid', '{}'::jsonb);
select tests.as_superuser();

do $$
begin
  perform set_config('role', 'anon', true);
  perform set_config('request.jwt.claims', '', true);
end $$;
select isnt_empty(
  format($f$ select * from storage.objects
             where bucket_id='avatars-public-optional' and name = %L $f$,
         :'owner_uid' || '/a.png'),
  'the public avatars bucket IS readable by anon (declared exception)');
select set_config('role', 'postgres', true);
select set_config('request.jwt.claims', '', true);
select set_config('request.jwt.claim.sub', '', true);

select * from finish();
rollback;
