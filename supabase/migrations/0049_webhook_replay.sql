-- P18a.3 — replay protection for the payment webhook skeleton. No provider is
-- connected; the table exists so the guard is real and testable, not claimed.
create table public.webhook_events (
  id           uuid primary key default gen_random_uuid(),
  provider     text not null,
  event_id     text not null,
  payload_hash text not null,
  received_at  timestamptz not null default now(),
  unique (provider, event_id)
);

alter table public.webhook_events enable row level security;

-- Server-only: no policy and no grant for authenticated/anon. Deliberately
-- NOT added to supabase_realtime.
revoke all on public.webhook_events from anon, authenticated;
grant all on public.webhook_events to service_role;

create or replace function public.record_webhook_event(
  p_provider text, p_event_id text, p_payload_hash text
) returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare v_id uuid;
begin
  insert into public.webhook_events (provider, event_id, payload_hash)
  values (p_provider, p_event_id, p_payload_hash)
  on conflict (provider, event_id) do nothing
  returning id into v_id;
  return v_id is not null;
end;
$$;

revoke all on function public.record_webhook_event(text, text, text) from public, anon, authenticated;
grant execute on function public.record_webhook_event(text, text, text) to service_role;
