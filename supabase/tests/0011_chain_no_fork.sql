create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

-- Two writers in the same session still serialise through the advisory lock;
-- the UNIQUE(prev_hash) constraint is what makes a fork impossible.
insert into public.audit_logs (actor_kind, action, target, data_origin)
select 'system', 'test.fork', 'test:f' || g, 'demo' from generate_series(1, 12) g;

select is(
  (select count(distinct prev_hash)::int from public.audit_logs),
  (select count(*)::int from public.audit_logs),
  'no two rows share a prev_hash — the chain never forks'
);

select is(
  (select count(*)::int from (
     select prev_hash, lag(row_hash) over (order by seq) as prior
     from public.audit_logs
   ) s where prior is not null and prev_hash <> prior),
  0,
  'the chain stays linear under a burst of inserts'
);

select * from finish();
rollback;
