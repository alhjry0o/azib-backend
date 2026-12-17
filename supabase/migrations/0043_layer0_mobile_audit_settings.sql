-- P18a.2 — additive layer-0 access for the mobile app. NEW migration; 0001-0016
-- are untouched. audit_logs is NOT opened: the RPC stamps the actor server-side
-- and verifies ownership of the target. Staff aal2 policies are unchanged.
create or replace function public.append_my_audit(
  p_action text, p_target text, p_meta jsonb default '{}'::jsonb
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare v_user uuid; v_id uuid;
begin
  v_user := (select auth.uid());
  if v_user is null then
    raise exception 'NO_SESSION' using errcode = '42501';
  end if;
  if p_action !~ '^[a-z][a-z0-9_]*\.[a-z0-9_.]+$' then
    raise exception 'AUDIT_ACTION_INVALID' using errcode = '22023';
  end if;
  if not private.owns_audit_target(p_target) then
    raise exception 'AUDIT_TARGET_FORBIDDEN' using errcode = '42501';
  end if;
  insert into public.audit_logs (actor_id, actor_kind, action, target, meta, data_origin)
  values (v_user, 'user', p_action, p_target, coalesce(p_meta, '{}'::jsonb), 'real')
  returning id into v_id;
  return v_id;
end $$;

revoke all on function public.append_my_audit(text, text, jsonb) from public, anon;
grant execute on function public.append_my_audit(text, text, jsonb) to authenticated, service_role;

create or replace function public.my_application_timeline(p_application_id uuid)
returns table (id uuid, action text, to_status text, created_at timestamptz)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.assistance_applications a
                 where a.id = p_application_id and a.applicant_id = (select auth.uid())) then
    raise exception 'APPLICATION_FORBIDDEN' using errcode = '42501';
  end if;
  return query
    select l.id, l.action, nullif(l.meta ->> 'to', '') as to_status, l.created_at
    from public.audit_logs l
    where l.target = 'application:' || p_application_id::text
      and l.action like 'application.%'
    order by l.created_at;
end $$;

revoke all on function public.my_application_timeline(uuid) from public, anon;
grant execute on function public.my_application_timeline(uuid) to authenticated, service_role;

-- Restricted settings projection. OWNER perspective; the definition is the
-- guard: only verified whitelisted keys survive, everything else is dropped.
create view public.public_settings as
select s.key,
       jsonb_strip_nulls(jsonb_build_object(
         'maxGroupSize', s.value -> 'maxGroupSize',
         'statsMinCount', s.value -> 'statsMinCount',
         'soukMaxActiveRequests', s.value -> 'soukMaxActiveRequests',
         'soukMaxItemImages', s.value -> 'soukMaxItemImages',
         'soukItemExpiryDays', s.value -> 'soukItemExpiryDays',
         'soukRequireItemReview', s.value -> 'soukRequireItemReview'
       )) as value,
       s.updated_at
from public.system_settings s
where s.key = 'system_settings';

revoke all on public.public_settings from anon, authenticated;
grant select on public.public_settings to authenticated;
