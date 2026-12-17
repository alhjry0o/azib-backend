-- P18a.2 — publication membership. Secret/aggregate tables are never published.
do $$
declare t text; tables text[] := array[
  'notifications','saved_items','partner_offers','donated_items','item_requests','souk_messages',
  'job_opportunities','job_applications','volunteer_tasks','group_weddings','wedding_participants',
  'wedding_join_requests','wedding_invitations','wedding_polls','wedding_votes','wedding_budgets',
  'wedding_budget_items','wedding_shares','wedding_agreements','wedding_service_requests',
  'wedding_messages','budget_plans','checklists'];
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    create publication supabase_realtime;
  end if;
  foreach t in array tables loop
    execute format('alter publication supabase_realtime add table public.%I', t);
  end loop;
end $$;
