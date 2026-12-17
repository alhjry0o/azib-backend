create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

select is((select count(*)::int from pg_publication_tables
  where pubname='supabase_realtime' and schemaname='public'
    and tablename in ('wedding_messages','wedding_votes','souk_messages','notifications',
                      'item_requests','job_applications','wedding_polls')),
  7, 'chat, votes and live workflows are published');

select is((select count(*)::int from pg_publication_tables
  where pubname='supabase_realtime' and schemaname='public'
    and tablename in ('reports','partner_verifications','ambassadors','charter_pledges',
                      'eligibility_assessments','dedup_fingerprints')),
  0, 'sensitive tables are never published');

select * from finish();
rollback;
