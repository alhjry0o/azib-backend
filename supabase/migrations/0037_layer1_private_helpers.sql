-- P18a.2 — ownership helpers. SECURITY DEFINER + empty search_path + qualified
-- names. The owner of these functions owns the tables and RLS is NOT forced,
-- so the inner read bypasses RLS and a policy may call them without 42P17.
create or replace function private.owns_partner(p_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.partner_businesses p
                 where p.id = p_id and p.owner_id = (select auth.uid()));
$$;

create or replace function private.owns_souk_item(p_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.donated_items i
                 where i.id = p_id and i.donor_id = (select auth.uid()));
$$;

create or replace function private.souk_request_party(p_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.item_requests r
    join public.donated_items i on i.id = r.item_id
    where r.id = p_id
      and ((select auth.uid()) = r.requester_id or (select auth.uid()) = i.donor_id)
  );
$$;

create or replace function private.owns_job(p_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.job_opportunities j
                 where j.id = p_id and j.publisher_id = (select auth.uid()));
$$;

create or replace function private.wedding_member_role(p_group uuid)
returns text language sql stable security definer set search_path = '' as $$
  select m.role::text from public.wedding_participants m
  where m.group_id = p_group and m.user_id = (select auth.uid()) and m.status = 'active'
  limit 1;
$$;

create or replace function private.is_wedding_member(p_group uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.wedding_member_role(p_group) is not null;
$$;

create or replace function private.wedding_can_edit(p_group uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce(private.wedding_member_role(p_group) in ('organizer','co_organizer'), false);
$$;

create or replace function private.owns_volunteer_profile(p_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.volunteer_profiles v
                 where v.id = p_id and v.user_id = (select auth.uid()));
$$;

create or replace function private.owns_ambassador(p_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.ambassadors a
                 where a.id = p_id and a.user_id = (select auth.uid()));
$$;

-- Resolves ownership of an audit target written by a mobile user. Unknown kinds
-- are refused (fail-closed) rather than accepted.
create or replace function private.owns_audit_target(p_target text)
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare
  v_kind text;
  v_id uuid;
begin
  if p_target !~ '^[a-z][a-z0-9_-]*:[0-9a-fA-F-]{36}$' then return false; end if;
  v_kind := split_part(p_target, ':', 1);
  v_id := split_part(p_target, ':', 2)::uuid;
  case v_kind
    when 'application' then
      return exists (select 1 from public.assistance_applications a
                     where a.id = v_id and a.applicant_id = (select auth.uid()));
    when 'donation' then
      return exists (select 1 from public.donations d
                     where d.id = v_id and d.donor_id = (select auth.uid()));
    when 'souk-item' then return private.owns_souk_item(v_id);
    when 'souk-request' then return private.souk_request_party(v_id);
    when 'offer' then
      return exists (select 1 from public.partner_offers o
                     where o.id = v_id and private.owns_partner(o.partner_id));
    when 'partner' then return private.owns_partner(v_id);
    when 'job' then return private.owns_job(v_id);
    when 'job-application' then
      return exists (select 1 from public.job_applications ja
                     where ja.id = v_id and ja.applicant_id = (select auth.uid()));
    when 'volunteer-task' then
      return exists (select 1 from public.volunteer_tasks t
                     where t.id = v_id and private.owns_volunteer_profile(t.volunteer_id));
    when 'wedding' then return private.is_wedding_member(v_id);
    else return false;
  end case;
end;
$$;

revoke all on function private.owns_partner(uuid) from public;
revoke all on function private.owns_souk_item(uuid) from public;
revoke all on function private.souk_request_party(uuid) from public;
revoke all on function private.owns_job(uuid) from public;
revoke all on function private.wedding_member_role(uuid) from public;
revoke all on function private.is_wedding_member(uuid) from public;
revoke all on function private.wedding_can_edit(uuid) from public;
revoke all on function private.owns_volunteer_profile(uuid) from public;
revoke all on function private.owns_ambassador(uuid) from public;
revoke all on function private.owns_audit_target(text) from public;

grant execute on function private.owns_partner(uuid) to authenticated, service_role;
grant execute on function private.owns_souk_item(uuid) to authenticated, service_role;
grant execute on function private.souk_request_party(uuid) to authenticated, service_role;
grant execute on function private.owns_job(uuid) to authenticated, service_role;
grant execute on function private.wedding_member_role(uuid) to authenticated, service_role;
grant execute on function private.is_wedding_member(uuid) to authenticated, service_role;
grant execute on function private.wedding_can_edit(uuid) to authenticated, service_role;
grant execute on function private.owns_volunteer_profile(uuid) to authenticated, service_role;
grant execute on function private.owns_ambassador(uuid) to authenticated, service_role;
grant execute on function private.owns_audit_target(text) to authenticated, service_role;
