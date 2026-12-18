-- P18a.3 — system-only expiry sweep. Callable directly and tested directly;
-- SCHEDULING is deferred (config.jsonc carries no cron section).
create or replace function public.expire_offers(p_now timestamptz default now())
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
begin
  with expired as (
    update public.partner_offers o
       set status = 'expired', updated_at = p_now
     where o.status = 'active'
       and o.deleted_at is null
       and o.valid_until is not null
       and o.valid_until <= p_now
    returning o.id
  )
  select count(*)::integer into v_count from expired;

  insert into public.audit_logs (actor_id, actor_kind, action, target, meta, data_origin)
  values (null, 'system', 'offer.expired.sweep', 'offer:sweep',
          jsonb_build_object('expired', v_count), 'real');

  return jsonb_build_object('expired', v_count, 'evaluatedAt', p_now);
end;
$$;

revoke all on function public.expire_offers(timestamptz) from public, anon, authenticated;
grant execute on function public.expire_offers(timestamptz) to service_role;
