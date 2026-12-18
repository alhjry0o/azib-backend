-- P18a.3 — idempotent donation intent. Same donor + same key returns the SAME
-- row; the partial unique index (0021) is the real guard against a race.
create or replace function public.create_donation_intent(
  p_program_id uuid,
  p_amount bigint,
  p_note text,
  p_anonymous boolean,
  p_idempotency_key text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_row public.donations;
  v_created boolean := false;
begin
  v_user := (select auth.uid());
  if v_user is null then
    raise exception 'NO_SESSION' using errcode = '42501';
  end if;
  if p_amount is null or p_amount <= 0 then
    raise exception 'INVALID_AMOUNT' using errcode = '22023';
  end if;
  if p_idempotency_key is null or length(btrim(p_idempotency_key)) = 0 then
    raise exception 'IDEMPOTENCY_KEY_REQUIRED' using errcode = '22023';
  end if;
  if p_program_id is not null and not exists (
    select 1 from public.assistance_programs p
    where p.id = p_program_id and p.deleted_at is null and p.status = 'open'
  ) then
    raise exception 'PROGRAM_NOT_OPEN' using errcode = '22023';
  end if;

  insert into public.donations (
    donor_id, program_id, amount, currency, status, note, anonymous,
    idempotency_key, data_origin
  ) values (
    v_user, p_program_id, p_amount, 'YER', 'intent_created', p_note,
    coalesce(p_anonymous, false), p_idempotency_key, 'real'
  )
  on conflict (donor_id, idempotency_key) where idempotency_key is not null do nothing
  returning * into v_row;

  if v_row.id is null then
    select * into v_row from public.donations d
    where d.donor_id = v_user and d.idempotency_key = p_idempotency_key;
  else
    v_created := true;
    insert into public.audit_logs (actor_id, actor_kind, action, target, meta, data_origin)
    values (v_user, 'user', 'donation.intent_created', 'donation:' || v_row.id::text,
            jsonb_build_object('to', 'intent_created'), 'real');
  end if;

  return jsonb_build_object(
    'id', v_row.id, 'status', v_row.status, 'amount', v_row.amount,
    'currency', v_row.currency, 'created', v_created
  );
end;
$$;

revoke all on function public.create_donation_intent(uuid, bigint, text, boolean, text) from public, anon;
grant execute on function public.create_donation_intent(uuid, bigint, text, boolean, text)
  to authenticated, service_role;
