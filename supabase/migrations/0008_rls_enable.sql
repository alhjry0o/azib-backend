-- AD09.2 — RLS on EVERY layer-0 table + the mandatory aal2 RESTRICTIVE policy.
-- NOTE: staff_role_assignments is ENABLED but NEVER FORCED — FORCE would subject
-- the SECURITY DEFINER helper to the policy and raise 42P17 (infinite recursion).
alter table public.roles                  enable row level security;
alter table public.permissions            enable row level security;
alter table public.role_permissions       enable row level security;
alter table public.staff_profiles         enable row level security;
alter table public.staff_role_assignments enable row level security;
alter table public.access_grants          enable row level security;
alter table public.sod_rules              enable row level security;
alter table public.staff_invitations      enable row level security;
alter table public.login_events           enable row level security;
alter table public.policy_versions        enable row level security;
alter table public.system_settings        enable row level security;
alter table public.audit_logs             enable row level security;
alter table public.audit_anchors          enable row level security;

-- A PERMISSIVE policy would be OR-combined and would NOT enforce aal2.
do $$
declare
  t text;
  tables text[] := array[
    'roles', 'permissions', 'role_permissions', 'staff_profiles',
    'staff_role_assignments', 'access_grants', 'sod_rules', 'staff_invitations',
    'login_events', 'policy_versions', 'system_settings', 'audit_logs', 'audit_anchors'
  ];
begin
  foreach t in array tables
  loop
    execute format(
      'create policy aal2_required on public.%I as restrictive for all to authenticated '
      || 'using ((select auth.jwt() ->> ''aal'') = ''aal2'') '
      || 'with check ((select auth.jwt() ->> ''aal'') = ''aal2'')',
      t
    );
  end loop;
end;
$$;
