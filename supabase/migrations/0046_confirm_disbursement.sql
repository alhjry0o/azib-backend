-- P18a.3 — beneficiary confirmation / dispute. Edge validates the edge with the
-- contracts machine; this guard MIRRORS the two allowed transitions so a
-- crafted client cannot skip a stage even by calling the RPC directly.
-- The application axis is recomputed by the 0024 trigger in the SAME transaction.
create or replace function public.confirm_disbursement_received(
  p_disbursement_id uuid,
  p_outcome text,
  p_note text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_row public.disbursements;
  v_owner uuid;
  v_now timestamptz := now();
  v_next public.finance_disbursement_status;
begin
  v_user := (select auth.uid());
  if v_user is null then
    raise exception 'NO_SESSION' using errcode = '42501';
  end if;
  if p_outcome not in ('confirmed', 'disputed') then
    raise exception 'INVALID_OUTCOME' using errcode = '22023';
  end if;

  select * into v_row from public.disbursements d where d.id = p_disbursement_id;
  if not found then
    raise exception 'DISBURSEMENT_NOT_FOUND' using errcode = '22023';
  end if;

  select a.applicant_id into v_owner from public.assistance_applications a
  where a.id = v_row.application_id;
  if v_owner is distinct from v_user then
    raise exception 'NOT_BENEFICIARY' using errcode = '42501';
  end if;

  if v_row.status <> 'paid_recorded' then
    raise exception 'INVALID_TRANSITION' using errcode = '22023';
  end if;
  if p_outcome = 'disputed' and (p_note is null or length(btrim(p_note)) = 0) then
    raise exception 'REASON_REQUIRED' using errcode = '22023';
  end if;

  v_next := p_outcome::public.finance_disbursement_status;

  update public.disbursements d
     set status = v_next,
         beneficiary_confirmed_at = case when p_outcome = 'confirmed' then v_now else null end,
         dispute_note = case when p_outcome = 'disputed' then p_note else null end,
         updated_at = v_now
   where d.id = p_disbursement_id
  returning * into v_row;

  insert into public.audit_logs (actor_id, actor_kind, action, target, meta, data_origin)
  values (v_user, 'user', 'disbursement.' || p_outcome, 'disbursement:' || p_disbursement_id::text,
          jsonb_build_object('from', 'paid_recorded', 'to', p_outcome), 'real');

  return jsonb_build_object(
    'id', v_row.id,
    'status', v_row.status,
    'applicationId', v_row.application_id,
    'disbursementStatus', (select a.disbursement_status from public.assistance_applications a
                           where a.id = v_row.application_id)
  );
end;
$$;

revoke all on function public.confirm_disbursement_received(uuid, text, text) from public, anon;
grant execute on function public.confirm_disbursement_received(uuid, text, text)
  to authenticated, service_role;
