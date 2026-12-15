-- AD09.3 — ONE canonical payload function shared by the writer and the verifier.
-- This REPLACES the trigger function (never an executed migration) so the hash
-- expression exists exactly once. Verification stays in SQL: reproducing
-- Postgres jsonb::text formatting in JS would be fragile and duplicative.

create or replace function private.audit_chain_payload(p_row public.audit_logs)
returns text
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_row.id,
    'actor_id', p_row.actor_id,
    'actor_kind', p_row.actor_kind,
    'action', p_row.action,
    'target', p_row.target,
    'meta', p_row.meta,
    'data_origin', p_row.data_origin,
    'created_at', p_row.created_at
  )::text;
$$;

revoke all on function private.audit_chain_payload(public.audit_logs) from public;

create or replace function private.audit_chain_assign()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_prev text;
begin
  perform pg_advisory_xact_lock(hashtext('public.audit_logs.chain')::bigint);

  select a.row_hash into v_prev
  from public.audit_logs a
  order by a.seq desc
  limit 1;

  if v_prev is null then
    v_prev := repeat('0', 64);
  end if;

  new.prev_hash := v_prev;
  new.row_hash := encode(
    extensions.digest(v_prev || private.audit_chain_payload(new), 'sha256'),
    'hex'
  );
  return new;
end;
$$;

revoke all on function private.audit_chain_assign() from public;

-- Caller-scoped verifier. RLS applies (SECURITY INVOKER) AND the sensitive
-- permission is checked here, so exposing it via PostgREST leaks nothing.
create or replace function public.verify_audit_chain()
returns jsonb
language plpgsql
stable
security invoker
set search_path = ''
as $$
declare
  r public.audit_logs;
  prev text := repeat('0', 64);
  expected text;
  counted bigint := 0;
  broken bigint := null;
  head text := repeat('0', 64);
begin
  if not private.has_permission('audit.integrity.verify') then
    raise exception 'AUDIT_VERIFY_FORBIDDEN' using errcode = '42501';
  end if;

  for r in select * from public.audit_logs order by seq loop
    counted := counted + 1;
    expected := encode(
      extensions.digest(r.prev_hash || private.audit_chain_payload(r), 'sha256'),
      'hex'
    );
    if broken is null and (r.prev_hash <> prev or r.row_hash <> expected) then
      broken := r.seq;
    end if;
    prev := r.row_hash;
    head := r.row_hash;
  end loop;

  return jsonb_build_object(
    'ok', broken is null,
    'length', counted,
    'headHash', head,
    'brokenAtSeq', broken
  );
end;
$$;

revoke all on function public.verify_audit_chain() from public, anon;
grant execute on function public.verify_audit_chain() to authenticated, service_role;
