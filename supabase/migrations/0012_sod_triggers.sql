-- AD09.2 — separation of duties enforced in the database. No bypass path.
create or replace function private.enforce_role_assignment_sod()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_privileged boolean;
  v_conflicts integer;
begin
  if new.granted_by is null then
    raise exception 'GRANTOR_REQUIRED';
  end if;

  if new.staff_id = new.granted_by then
    raise exception 'SELF_GRANT_FORBIDDEN';
  end if;

  select r.is_privileged into v_privileged from public.roles r where r.id = new.role_id;
  if v_privileged is null then
    raise exception 'UNKNOWN_ROLE';
  end if;

  if v_privileged then
    if new.second_approver_id is null
       or new.second_approver_id = new.granted_by
       or new.second_approver_id = new.staff_id then
      raise exception 'TWO_PERSON_REQUIRED';
    end if;
  end if;

  -- Auditor is exclusive: it may never coexist with a live executive role.
  if new.revoked_at is null then
    if new.role_id = 'auditor' then
      select count(*) into v_conflicts
      from public.staff_role_assignments a
      where a.staff_id = new.staff_id
        and a.role_id <> 'auditor'
        and a.revoked_at is null
        and (tg_op <> 'UPDATE' or a.id <> new.id);
      if v_conflicts > 0 then
        raise exception 'AUDITOR_ROLE_CONFLICT';
      end if;
    else
      select count(*) into v_conflicts
      from public.staff_role_assignments a
      where a.staff_id = new.staff_id
        and a.role_id = 'auditor'
        and a.revoked_at is null;
      if v_conflicts > 0 then
        raise exception 'AUDITOR_ROLE_CONFLICT';
      end if;
    end if;
  end if;

  return new;
end;
$$;

revoke all on function private.enforce_role_assignment_sod() from public;

create trigger staff_role_assignments_sod
  before insert or update on public.staff_role_assignments
  for each row execute function private.enforce_role_assignment_sod();

create or replace function private.enforce_access_grant_sod()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.reason_key is null or length(btrim(new.reason_key)) = 0 then
    raise exception 'REASON_REQUIRED';
  end if;

  if new.status = 'active' then
    if new.approved_by is null or new.approved_by = new.staff_id then
      raise exception 'TWO_PERSON_REQUIRED';
    end if;
    if new.starts_at is null or new.expires_at is null then
      raise exception 'GRANT_WINDOW_REQUIRED';
    end if;
  end if;

  return new;
end;
$$;

revoke all on function private.enforce_access_grant_sod() from public;

create trigger access_grants_sod
  before insert or update on public.access_grants
  for each row execute function private.enforce_access_grant_sod();
