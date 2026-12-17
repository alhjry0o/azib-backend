-- P18a.1 — the donor's ONLY post-creation write is cancelling an intent before
-- handoff (assertClientDonationWrite). Enforced in the database so a crafted
-- client cannot mark its own donation verified.

create or replace function private.donations_client_guard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- The server (service_role) owns every other transition.
  if current_user <> 'authenticated' then
    return new;
  end if;

  if new.status is distinct from old.status then
    if old.status <> 'intent_created' or new.status <> 'cancelled' then
      raise exception 'CLIENT_WRITE_FORBIDDEN';
    end if;
  end if;

  if new.verified_at is distinct from old.verified_at
     or new.verified_by is distinct from old.verified_by
     or new.receipt_number is distinct from old.receipt_number
     or new.provider_reference is distinct from old.provider_reference
     or new.amount is distinct from old.amount
     or new.donor_id is distinct from old.donor_id then
    raise exception 'CLIENT_WRITE_FORBIDDEN';
  end if;

  return new;
end;
$$;

revoke all on function private.donations_client_guard() from public;

create trigger donations_client_guard_before_update
  before update on public.donations
  for each row execute function private.donations_client_guard();
