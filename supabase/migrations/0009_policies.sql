-- AD09.2 — PERMISSIVE policies. Deny by default: a table with no matching
-- policy grants nothing. audit_logs / audit_anchors have NO update/delete policy.

-- Catalog tables are readable by any authenticated staff session (aal2 enforced).
create policy catalog_read_roles on public.roles
  as permissive for select to authenticated using (true);
create policy catalog_read_permissions on public.permissions
  as permissive for select to authenticated using (true);
create policy catalog_read_role_permissions on public.role_permissions
  as permissive for select to authenticated using (true);
create policy catalog_read_sod_rules on public.sod_rules
  as permissive for select to authenticated using (true);

-- staff_profiles: SELECT only. No write policy exists (Edge/service role creates).
create policy staff_profiles_self_read on public.staff_profiles
  as permissive for select to authenticated
  using (user_id = (select auth.uid()));
create policy staff_profiles_admin_read on public.staff_profiles
  as permissive for select to authenticated
  using (private.has_permission('users.profile.read'));

-- staff_role_assignments: own rows never call the helper (no recursion at all).
create policy assignments_self_read on public.staff_role_assignments
  as permissive for select to authenticated
  using (
    staff_id in (select sp.id from public.staff_profiles sp where sp.user_id = (select auth.uid()))
  );
create policy assignments_admin_read on public.staff_role_assignments
  as permissive for select to authenticated
  using (private.has_permission('rbac.role.read'));
create policy assignments_admin_insert on public.staff_role_assignments
  as permissive for insert to authenticated
  with check (private.has_permission('rbac.role.assign'));
create policy assignments_admin_update on public.staff_role_assignments
  as permissive for update to authenticated
  using (private.has_permission('rbac.role.assign'))
  with check (private.has_permission('rbac.role.assign'));

-- access_grants: a staff member requests for themselves; approval is privileged.
create policy grants_self_read on public.access_grants
  as permissive for select to authenticated
  using (
    staff_id in (select sp.id from public.staff_profiles sp where sp.user_id = (select auth.uid()))
  );
create policy grants_admin_read on public.access_grants
  as permissive for select to authenticated
  using (private.has_permission('rbac.grant.read'));
create policy grants_self_request on public.access_grants
  as permissive for insert to authenticated
  with check (
    status = 'requested'
    and staff_id in (select sp.id from public.staff_profiles sp where sp.user_id = (select auth.uid()))
  );
create policy grants_admin_update on public.access_grants
  as permissive for update to authenticated
  using (private.has_permission('rbac.role.assign'))
  with check (private.has_permission('rbac.role.assign'));

create policy invitations_admin_read on public.staff_invitations
  as permissive for select to authenticated
  using (private.has_permission('auth.account.read'));
create policy invitations_admin_update on public.staff_invitations
  as permissive for update to authenticated
  using (private.has_permission('auth.account.update'))
  with check (private.has_permission('auth.account.update'));

create policy login_events_self_read on public.login_events
  as permissive for select to authenticated
  using (
    staff_id in (select sp.id from public.staff_profiles sp where sp.user_id = (select auth.uid()))
  );
create policy login_events_admin_read on public.login_events
  as permissive for select to authenticated
  using (private.has_permission('auth.session.read'));

create policy audit_logs_read on public.audit_logs
  as permissive for select to authenticated
  using (private.has_permission('audit.entry.read'));
create policy audit_logs_append on public.audit_logs
  as permissive for insert to authenticated
  with check (private.has_permission('audit.entry.append'));

create policy audit_anchors_read on public.audit_anchors
  as permissive for select to authenticated
  using (private.has_permission('audit.entry.read'));
create policy audit_anchors_append on public.audit_anchors
  as permissive for insert to authenticated
  with check (private.has_permission('audit.integrity.verify'));

create policy settings_read on public.system_settings
  as permissive for select to authenticated
  using (private.has_permission('settings.config.read'));
create policy settings_update on public.system_settings
  as permissive for update to authenticated
  using (private.has_permission('settings.config.update'))
  with check (private.has_permission('settings.config.update'));

create policy policy_versions_read on public.policy_versions
  as permissive for select to authenticated
  using (private.has_permission('settings.policy.read'));
create policy policy_versions_publish on public.policy_versions
  as permissive for insert to authenticated
  with check (private.has_permission('settings.policy.publish'));
create policy policy_versions_update on public.policy_versions
  as permissive for update to authenticated
  using (private.has_permission('settings.policy.publish'))
  with check (private.has_permission('settings.policy.publish'));
