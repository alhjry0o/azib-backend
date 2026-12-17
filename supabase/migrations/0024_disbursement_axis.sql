-- P18a.1 — atomic derivation of the application's admin disbursement axis.
-- Closes open item #125: the axis is recomputed in the SAME transaction as the
-- disbursement change, from ALL rows, taking the LEAST advanced live row.
-- A client can never write it (column grant absent in 0023).

create or replace function private.axis_rank(p_status public.finance_disbursement_status)
returns integer
language sql
immutable
set search_path = ''
as $$
  -- rejected consumes no cap and represents no live money => ignored (null).
  -- disputed returns to financial review => 'approved' (lossy, declared).
  select case p_status
    when 'rejected'      then null
    when 'disputed'      then 2
    when 'pending'       then 1
    when 'proposed'      then 1
    when 'approved'      then 2
    when 'paid_recorded' then 3
    when 'confirmed'     then 4
  end;
$$;

revoke all on function private.axis_rank(public.finance_disbursement_status) from public;

create or replace function private.recompute_disbursement_axis(p_application_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_rank integer;
  v_axis public.disbursement_axis_status;
begin
  select coalesce(min(private.axis_rank(d.status)), 0) into v_rank
  from public.disbursements d
  where d.application_id = p_application_id;

  v_axis := case v_rank
    when 1 then 'proposed'::public.disbursement_axis_status
    when 2 then 'approved'::public.disbursement_axis_status
    when 3 then 'paid_recorded'::public.disbursement_axis_status
    when 4 then 'confirmed'::public.disbursement_axis_status
    else 'none'::public.disbursement_axis_status
  end;

  update public.assistance_applications a
     set disbursement_status = v_axis,
         updated_at = now()
   where a.id = p_application_id
     and a.disbursement_status is distinct from v_axis;
end;
$$;

revoke all on function private.recompute_disbursement_axis(uuid) from public;

create or replace function private.disbursements_axis_trigger()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    perform private.recompute_disbursement_axis(old.application_id);
    return old;
  end if;
  perform private.recompute_disbursement_axis(new.application_id);
  if tg_op = 'UPDATE' and new.application_id is distinct from old.application_id then
    perform private.recompute_disbursement_axis(old.application_id);
  end if;
  return new;
end;
$$;

revoke all on function private.disbursements_axis_trigger() from public;

create trigger disbursements_recompute_axis
  after insert or update or delete on public.disbursements
  for each row execute function private.disbursements_axis_trigger();

-- A disbursement may only exist for a request that is approved, closed or
-- suspended. This guarantees the derived axis can never break the cross-axis
-- invariant declared in 0020.
create or replace function private.disbursements_guard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.application_status;
begin
  select a.status into v_status
  from public.assistance_applications a
  where a.id = new.application_id;

  if v_status is null then
    raise exception 'APPLICATION_NOT_FOUND';
  end if;
  if v_status not in ('approved', 'closed', 'suspended') then
    raise exception 'APPLICATION_NOT_APPROVED';
  end if;
  return new;
end;
$$;

revoke all on function private.disbursements_guard() from public;

create trigger disbursements_guard_before_write
  before insert or update on public.disbursements
  for each row execute function private.disbursements_guard();

-- Shared updated_at maintenance for the layer-1 tables that carry the column.
create or replace function private.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

revoke all on function private.touch_updated_at() from public;

do $$
declare
  t text;
  tables text[] := array[
    'profiles', 'assistance_programs', 'assistance_applications', 'donations', 'disbursements'
  ];
begin
  foreach t in array tables loop
    execute format(
      'create trigger %I before update on public.%I for each row execute function private.touch_updated_at()',
      t || '_touch_updated_at', t
    );
  end loop;
end;
$$;
