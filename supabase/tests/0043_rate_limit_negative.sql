-- P19.1 — the limiter itself must not become an attack surface.
create extension if not exists pgtap with schema extensions;
begin;
select plan(7);

select ok(
  (select c.relrowsecurity from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='public' and c.relname='edge_rate_limits'),
  'edge_rate_limits has RLS enabled');

select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema='public' and table_name='edge_rate_limits'
      and grantee in ('anon','authenticated')),
  0, 'edge_rate_limits grants nothing to anon or authenticated');

select is(
  (select count(*)::int from pg_publication_tables
    where pubname='supabase_realtime' and schemaname='public' and tablename='edge_rate_limits'),
  0, 'edge_rate_limits is not published');

select tests.make_user() as some_uid \gset
select tests.as_user(:'some_uid', 'aal1');
select throws_ok(
  $$ select public.consume_rate_limit('x', 1, 60) $$,
  '42501', null, 'an app session cannot execute the limiter RPC');
select tests.as_superuser();

select is(
  (public.consume_rate_limit('probe-key', 2, 60) ->> 'allowed')::boolean,
  true, 'the first call is allowed');
select is(
  (public.consume_rate_limit('probe-key', 2, 60) ->> 'allowed')::boolean,
  true, 'the second call is allowed at the limit');

select throws_ok(
  $$ select public.consume_rate_limit('', 1, 60) $$,
  '22023', 'RATE_KEY_REQUIRED', 'an empty key is refused');

select * from finish();
rollback;
