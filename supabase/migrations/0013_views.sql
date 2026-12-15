-- AD09.2 — caller-scoped views for Edge authorization (AD09.3).
-- security_invoker = true: the view inherits the CALLER's privileges/RLS,
-- so it can never become a privilege-escalation window.
create view public.my_role_assignments
with (security_invoker = true) as
select a.*
from public.staff_role_assignments a
join public.staff_profiles sp on sp.id = a.staff_id
where sp.user_id = (select auth.uid());

create view public.my_permissions
with (security_invoker = true) as
select distinct rp.permission_id, a.regions
from public.staff_role_assignments a
join public.staff_profiles sp on sp.id = a.staff_id
join public.role_permissions rp on rp.role_id = a.role_id
where sp.user_id = (select auth.uid())
  and a.revoked_at is null
  and a.starts_at <= now()
  and (a.ends_at is null or a.ends_at > now());

revoke all on public.my_role_assignments, public.my_permissions from anon, authenticated;
grant select on public.my_role_assignments, public.my_permissions to authenticated;
