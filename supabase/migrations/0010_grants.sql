-- AD09.2 — REVOKE FIRST, then grant explicitly. Policies do NOT cancel grants:
-- without this revoke the default PUBLIC/anon grants would stay in force.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke all on all functions in schema public from anon, authenticated;

-- anon receives NOTHING on layer 0.

grant select on public.roles, public.permissions, public.role_permissions, public.sod_rules
  to authenticated;

-- staff_profiles: SELECT only (no UPDATE grant, no write policy).
grant select on public.staff_profiles to authenticated;

grant select, insert, update on public.staff_role_assignments to authenticated;
grant select, insert, update on public.access_grants to authenticated;
grant select, update on public.staff_invitations to authenticated;
grant select on public.login_events to authenticated;

-- Append-only: INSERT and SELECT, never UPDATE/DELETE/TRUNCATE.
grant select, insert on public.audit_logs to authenticated;
grant select, insert on public.audit_anchors to authenticated;

grant select, update on public.system_settings to authenticated;
grant select, insert, update on public.policy_versions to authenticated;

grant usage on all sequences in schema public to authenticated, service_role;

-- service_role is server-side only, and even it may not rewrite the audit trail.
grant all on all tables in schema public to service_role;
grant usage on all sequences in schema public to service_role;

revoke update, delete, truncate on public.audit_logs from public, anon, authenticated, service_role;
revoke update, delete, truncate on public.audit_anchors from public, anon, authenticated, service_role;
