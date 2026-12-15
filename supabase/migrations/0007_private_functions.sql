-- AD09.2 — authorization helpers. SECURITY DEFINER + empty search_path +
-- fully qualified names + explicit revoke/grant. `private` is never exposed.
create or replace function private.has_permission(
  p_permission_id text,
  p_region_id text default null
) returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_staff uuid;
begin
  -- aal2 is mandatory. A missing claim is treated as aal1.
  if coalesce((select auth.jwt() ->> 'aal'), '') <> 'aal2' then
    return false;
  end if;

  v_user := (select auth.uid());
  if v_user is null then
    return false;
  end if;

  select sp.id into v_staff
  from public.staff_profiles sp
  where sp.user_id = v_user and sp.status = 'active'
  limit 1;

  if v_staff is null then
    return false;
  end if;

  if exists (
    select 1
    from public.staff_role_assignments a
    join public.role_permissions rp on rp.role_id = a.role_id
    where a.staff_id = v_staff
      and rp.permission_id = p_permission_id
      and a.revoked_at is null
      and a.starts_at <= now()
      and (a.ends_at is null or a.ends_at > now())
      and (
        p_region_id is null
        or cardinality(a.regions) = 0
        or p_region_id = any (a.regions)
      )
  ) then
    return true;
  end if;

  -- JIT elevation: an active, unrevoked, time-bounded grant.
  return exists (
    select 1
    from public.access_grants g
    where g.staff_id = v_staff
      and g.permission_id = p_permission_id
      and g.status = 'active'
      and g.revoked_at is null
      and g.starts_at is not null
      and g.starts_at <= now()
      and g.expires_at is not null
      and g.expires_at > now()
  );
end;
$$;

create or replace function private.has_role(p_role_id text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_staff uuid;
begin
  if coalesce((select auth.jwt() ->> 'aal'), '') <> 'aal2' then
    return false;
  end if;

  v_user := (select auth.uid());
  if v_user is null then
    return false;
  end if;

  select sp.id into v_staff
  from public.staff_profiles sp
  where sp.user_id = v_user and sp.status = 'active'
  limit 1;

  if v_staff is null then
    return false;
  end if;

  return exists (
    select 1
    from public.staff_role_assignments a
    where a.staff_id = v_staff
      and a.role_id = p_role_id
      and a.revoked_at is null
      and a.starts_at <= now()
      and (a.ends_at is null or a.ends_at > now())
  );
end;
$$;

revoke all on function private.has_permission(text, text) from public;
revoke all on function private.has_role(text) from public;

grant execute on function private.has_permission(text, text) to authenticated, service_role;
grant execute on function private.has_role(text) to authenticated, service_role;
