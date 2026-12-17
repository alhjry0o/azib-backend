create extension if not exists pgtap with schema extensions;
begin;
select plan(5);

select tests.make_user() as owner \gset
select tests.make_user() as stranger \gset
select tests.make_application(:'owner') as app \gset
select tests.as_user(:'owner','aal1');

select isnt_empty(format($f$ select public.append_my_audit('application.note', %L, '{}'::jsonb) $f$,
  'application:' || :'app'), 'the owner may append an audit event for its own application');

select throws_ok(format($f$ select public.append_my_audit('application.note', %L, '{}'::jsonb) $f$,
  'application:' || gen_random_uuid()::text),
  '42501', 'AUDIT_TARGET_FORBIDDEN', 'an unowned target is refused');

select throws_ok($$ select public.append_my_audit('DROP TABLE', 'application:' || gen_random_uuid()::text) $$,
  '22023', 'AUDIT_ACTION_INVALID', 'a malformed action is refused');

select isnt_empty(format($f$ select * from public.my_application_timeline(%L) $f$, :'app'),
  'the owner reads its own timeline through the RPC');

select tests.as_user(:'stranger','aal1');
select throws_ok(format($f$ select * from public.my_application_timeline(%L) $f$, :'app'),
  '42501', 'APPLICATION_FORBIDDEN', 'a stranger cannot read another timeline');

select tests.as_superuser();
select * from finish();
rollback;
