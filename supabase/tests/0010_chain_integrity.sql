create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

select tests.bootstrap_admin() as admin \gset

insert into public.audit_logs (actor_kind, action, target, data_origin)
values ('system','test.a','test:a','demo'),
       ('system','test.b','test:b','demo'),
       ('system','test.c','test:c','demo');

select is(
  (select prev_hash from public.audit_logs order by seq limit 1),
  repeat('0', 64),
  'the genesis row links to 64 zeros'
);

select is(
  (select count(*)::int from (
     select prev_hash, lag(row_hash) over (order by seq) as prior
     from public.audit_logs
   ) s where prior is not null and prev_hash <> prior),
  0,
  'every row links to the previous row_hash'
);

select tests.as_staff(tests.user_of(:'admin'), 'aal2');
select is(
  (public.verify_audit_chain() ->> 'ok')::boolean,
  true,
  'verify_audit_chain reports an intact chain'
);
select tests.as_superuser();

select is(
  (public.verify_audit_chain() ->> 'brokenAtSeq'),
  null,
  'no broken sequence is reported'
);

select * from finish();
rollback;
