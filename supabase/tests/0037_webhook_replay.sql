create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

select is(
  public.record_webhook_event('demo-provider', 'evt-1', repeat('c', 64)),
  true, 'the first delivery is recorded'
);
select is(
  public.record_webhook_event('demo-provider', 'evt-1', repeat('c', 64)),
  false, 'a replayed delivery is refused by the unique guard'
);
select is(
  (select count(*)::int from public.webhook_events),
  1, 'exactly one row exists for the event'
);
select is(
  (select count(*)::int from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public'
      and tablename = 'webhook_events'),
  0, 'the webhook table is never published to realtime'
);

select * from finish();
rollback;
