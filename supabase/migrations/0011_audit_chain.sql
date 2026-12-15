-- AD09.2 — hash chain + hard immutability for the audit trail.
create or replace function private.audit_chain_assign()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_prev text;
  v_payload jsonb;
begin
  -- Serialize writers so two concurrent inserts can never fork the chain.
  perform pg_advisory_xact_lock(hashtext('public.audit_logs.chain')::bigint);

  select a.row_hash into v_prev
  from public.audit_logs a
  order by a.seq desc
  limit 1;

  if v_prev is null then
    v_prev := repeat('0', 64);
  end if;

  new.prev_hash := v_prev;

  -- jsonb orders keys deterministically, so the canonical form is stable.
  v_payload := jsonb_build_object(
    'id', new.id,
    'actor_id', new.actor_id,
    'actor_kind', new.actor_kind,
    'action', new.action,
    'target', new.target,
    'meta', new.meta,
    'data_origin', new.data_origin,
    'created_at', new.created_at
  );

  new.row_hash := encode(extensions.digest(v_prev || v_payload::text, 'sha256'), 'hex');
  return new;
end;
$$;

revoke all on function private.audit_chain_assign() from public;

create trigger audit_logs_chain
  before insert on public.audit_logs
  for each row execute function private.audit_chain_assign();

create or replace function private.audit_forbid_mutation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  raise exception 'AUDIT_IMMUTABLE: % on % is forbidden', tg_op, tg_table_name;
end;
$$;

revoke all on function private.audit_forbid_mutation() from public;

create trigger audit_logs_no_row_mutation
  before update or delete on public.audit_logs
  for each row execute function private.audit_forbid_mutation();

create trigger audit_logs_no_truncate
  before truncate on public.audit_logs
  for each statement execute function private.audit_forbid_mutation();

create trigger audit_anchors_no_row_mutation
  before update or delete on public.audit_anchors
  for each row execute function private.audit_forbid_mutation();

create trigger audit_anchors_no_truncate
  before truncate on public.audit_anchors
  for each statement execute function private.audit_forbid_mutation();
