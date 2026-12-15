create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

insert into public.audit_logs (actor_kind, action, target, data_origin)
values ('system', 'test.append', 'test:1', 'demo');

select throws_ok(
  $$ update public.audit_logs set action = 'tampered' where target = 'test:1' $$,
  'P0001', 'AUDIT_IMMUTABLE: UPDATE on audit_logs is forbidden',
  'UPDATE on audit_logs is refused by the trigger'
);

select throws_ok(
  $$ delete from public.audit_logs where target = 'test:1' $$,
  'P0001', 'AUDIT_IMMUTABLE: DELETE on audit_logs is forbidden',
  'DELETE on audit_logs is refused by the trigger'
);

select throws_ok(
  $$ truncate public.audit_logs $$,
  'P0001', 'AUDIT_IMMUTABLE: TRUNCATE on audit_logs is forbidden',
  'TRUNCATE on audit_logs is refused by the trigger'
);

select * from finish();
rollback;
