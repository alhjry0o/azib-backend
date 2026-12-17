create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname='public' and c.relkind='r' and not c.relrowsecurity),
  0, 'every public table still has RLS enabled'
);

select is(
  (select count(*)::int from information_schema.column_privileges
    where table_schema='public' and grantee='authenticated' and privilege_type='UPDATE'
      and table_name='partner_offers' and column_name='status'),
  0, 'a client cannot UPDATE an offer status'
);

select is(
  (select count(*)::int from information_schema.column_privileges
    where table_schema='public' and grantee='authenticated' and privilege_type='UPDATE'
      and table_name in ('job_opportunities','donated_items','volunteer_tasks','group_weddings',
                         'item_requests','reports','wedding_polls','wedding_budgets')
      and column_name='status'),
  0, 'no client UPDATE on any layer-1 workflow status'
);

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='public' and c.relkind='v'
      and c.relname in ('my_saves','my_reports','my_weddings','my_volunteer_tasks')
      and c.reloptions::text like '%security_invoker=true%'),
  4, 'every my_* view is security_invoker'
);

select * from finish();
rollback;
