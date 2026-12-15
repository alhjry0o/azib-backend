-- AD09.3 — owner decision: staff invitation validity is SEVEN days, expressed as
-- a SERVER POLICY (versioned + changeable), never as a free client input.
-- No other default value is invented here.

insert into public.policy_versions (key, version, status, value, published_at)
values ('staff_invitation', 1, 'published', '{"ttlDays":7}'::jsonb, now())
on conflict (key, version) do nothing;

insert into public.system_settings (key, value, active_policy_version_id)
select 'staff_invitation', '{"ttlDays":7}'::jsonb, pv.id
from public.policy_versions pv
where pv.key = 'staff_invitation' and pv.version = 1
on conflict (key) do nothing;

-- Fail-closed reader: a missing or malformed policy raises instead of guessing.
create or replace function private.staff_invitation_ttl_days()
returns integer
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  raw text;
  days integer;
begin
  select s.value ->> 'ttlDays' into raw
  from public.system_settings s
  where s.key = 'staff_invitation';

  if raw is null then
    raise exception 'INVITATION_TTL_POLICY_MISSING';
  end if;
  if raw !~ '^[0-9]+$' then
    raise exception 'INVITATION_TTL_POLICY_INVALID';
  end if;

  days := raw::integer;
  if days <= 0 then
    raise exception 'INVITATION_TTL_POLICY_INVALID';
  end if;
  return days;
end;
$$;

revoke all on function private.staff_invitation_ttl_days() from public;
grant execute on function private.staff_invitation_ttl_days() to authenticated, service_role;

-- The server stamps expiry. Any client-supplied expires_at is overridden.
create or replace function private.staff_invitations_set_expiry()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.created_at := coalesce(new.created_at, now());
  new.expires_at := new.created_at + make_interval(days => private.staff_invitation_ttl_days());
  return new;
end;
$$;

revoke all on function private.staff_invitations_set_expiry() from public;

create trigger staff_invitations_set_expiry
  before insert on public.staff_invitations
  for each row execute function private.staff_invitations_set_expiry();
