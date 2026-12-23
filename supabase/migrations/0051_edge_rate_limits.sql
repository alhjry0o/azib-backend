-- P19.1 — DB-backed rate limiting for Edge Functions.
-- Edge code must hold NO mutable global state, so the counter lives here.
--
-- These counters are EPHEMERAL INFRASTRUCTURE, not user records: the key is
-- "<function>:<actor uuid>" and no IP, email or payload is stored. The RPC keeps
-- only the two most recent windows per key, so no purge schedule is required
-- and nothing here falls under the pending retention decision (#7).
--
-- Deny by default: RLS enabled, NO policy, NO grant to anon/authenticated,
-- and deliberately NOT added to supabase_realtime.

create table public.edge_rate_limits (
  bucket_key   text        not null,
  window_start timestamptz not null,
  hits         integer     not null default 0 check (hits >= 0),
  updated_at   timestamptz not null default now(),
  primary key (bucket_key, window_start)
);

alter table public.edge_rate_limits enable row level security;

revoke all on public.edge_rate_limits from public, anon, authenticated;
grant all on public.edge_rate_limits to service_role;

comment on table public.edge_rate_limits is
  'Ephemeral Edge rate-limit counters. Service role only. Never published.';

-- Fixed-window counter. Atomic upsert so concurrent callers cannot both pass.
create or replace function public.consume_rate_limit(
  p_key text,
  p_limit integer,
  p_window_seconds integer
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_window timestamptz;
  v_hits integer;
  v_reset timestamptz;
begin
  if p_key is null or length(btrim(p_key)) = 0 then
    raise exception 'RATE_KEY_REQUIRED' using errcode = '22023';
  end if;
  if p_limit is null or p_limit <= 0 then
    raise exception 'RATE_LIMIT_INVALID' using errcode = '22023';
  end if;
  if p_window_seconds is null or p_window_seconds <= 0 then
    raise exception 'RATE_WINDOW_INVALID' using errcode = '22023';
  end if;

  v_window := to_timestamp(
    floor(extract(epoch from now()) / p_window_seconds) * p_window_seconds
  );
  v_reset := v_window + make_interval(secs => p_window_seconds);

  insert into public.edge_rate_limits as r (bucket_key, window_start, hits, updated_at)
  values (p_key, v_window, 1, now())
  on conflict (bucket_key, window_start)
    do update set hits = r.hits + 1, updated_at = now()
  returning r.hits into v_hits;

  -- Self-maintaining: keep the current and the previous window only.
  delete from public.edge_rate_limits e
  where e.bucket_key = p_key
    and e.window_start < v_window - make_interval(secs => p_window_seconds);

  return jsonb_build_object(
    'allowed', v_hits <= p_limit,
    'hits', v_hits,
    'limit', p_limit,
    'windowStart', v_window,
    'resetAt', v_reset
  );
end;
$$;

revoke all on function public.consume_rate_limit(text, integer, integer)
  from public, anon, authenticated;
grant execute on function public.consume_rate_limit(text, integer, integer) to service_role;
