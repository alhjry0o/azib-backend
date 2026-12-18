-- P18a.3 — export + archive/de-identify/revoke. NO hard delete of important
-- records and NO invented retention window: the purge decision stays open.
-- budget_plans / checklists had no deleted_at, so archiving them was impossible;
-- the column is added HERE (new migration), never by editing 0036.
alter table public.budget_plans add column if not exists deleted_at timestamptz;
alter table public.checklists   add column if not exists deleted_at timestamptz;

create or replace function public.export_my_data()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user uuid;
begin
  v_user := (select auth.uid());
  if v_user is null then
    raise exception 'NO_SESSION' using errcode = '42501';
  end if;

  -- Own rows ONLY. No counterparty profile, no phone of another user, no
  -- reviewer note, no advisory score (scoreVisibility is 'hidden').
  return jsonb_build_object(
    'exportedAt', now(),
    'profile', (select jsonb_build_object(
        'displayName', p.display_name, 'gender', p.gender,
        'maritalStatus', p.marital_status, 'city', p.city, 'phone', p.phone,
        'createdAt', p.created_at)
      from public.profiles p where p.user_id = v_user and p.deleted_at is null),
    'roles', (select coalesce(jsonb_agg(jsonb_build_object('role', r.role, 'grantedAt', r.granted_at)), '[]'::jsonb)
      from public.user_roles r where r.user_id = v_user and r.revoked_at is null),
    'consents', (select coalesce(jsonb_agg(jsonb_build_object(
        'kind', c.kind, 'version', c.version, 'grantedAt', c.granted_at, 'revokedAt', c.revoked_at)), '[]'::jsonb)
      from public.consents c where c.user_id = v_user),
    'applications', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', a.id, 'referenceNumber', a.reference_number, 'status', a.status,
        'appealStatus', a.appeal_status, 'disbursementStatus', a.disbursement_status,
        'requestedAmount', a.requested_amount, 'notes', a.notes,
        'submittedAt', a.submitted_at, 'createdAt', a.created_at)), '[]'::jsonb)
      from public.assistance_applications a where a.applicant_id = v_user and a.deleted_at is null),
    'documents', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', d.id, 'kind', d.kind, 'fileName', d.file_name, 'uploadedAt', d.uploaded_at)), '[]'::jsonb)
      from public.application_documents d
      join public.assistance_applications a on a.id = d.application_id
      where a.applicant_id = v_user),
    'donations', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', dn.id, 'amount', dn.amount, 'status', dn.status,
        'receiptNumber', dn.receipt_number, 'createdAt', dn.created_at)), '[]'::jsonb)
      from public.donations dn where dn.donor_id = v_user and dn.deleted_at is null),
    'disbursements', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', x.id, 'amount', x.amount, 'status', x.status,
        'beneficiaryConfirmedAt', x.beneficiary_confirmed_at)), '[]'::jsonb)
      from public.disbursements x
      join public.assistance_applications a on a.id = x.application_id
      where a.applicant_id = v_user),
    'itemRequests', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', q.id, 'itemId', q.item_id, 'status', q.status, 'createdAt', q.created_at)), '[]'::jsonb)
      from public.item_requests q where q.requester_id = v_user),
    'donatedItems', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', i.id, 'title', i.title, 'status', i.status, 'createdAt', i.created_at)), '[]'::jsonb)
      from public.donated_items i where i.donor_id = v_user and i.deleted_at is null),
    'jobApplications', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', ja.id, 'jobId', ja.job_id, 'status', ja.status, 'submittedAt', ja.submitted_at)), '[]'::jsonb)
      from public.job_applications ja where ja.applicant_id = v_user),
    'weddingMemberships', (select coalesce(jsonb_agg(jsonb_build_object(
        'groupId', m.group_id, 'role', m.role, 'status', m.status, 'joinedAt', m.joined_at)), '[]'::jsonb)
      from public.wedding_participants m where m.user_id = v_user),
    'charterPledges', (select coalesce(jsonb_agg(jsonb_build_object(
        'initiativeKey', cp.initiative_key, 'consentedAt', cp.consented_at,
        'withdrawnAt', cp.withdrawn_at)), '[]'::jsonb)
      from public.charter_pledges cp where cp.user_id = v_user),
    'budgetPlans', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', bp.id, 'name', bp.name, 'savedAmount', bp.saved_amount,
        'targetDate', bp.target_date)), '[]'::jsonb)
      from public.budget_plans bp where bp.owner_id = v_user and bp.deleted_at is null),
    'checklists', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', cl.id, 'templateKey', cl.template_key)), '[]'::jsonb)
      from public.checklists cl where cl.owner_id = v_user and cl.deleted_at is null),
    'notifications', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', n.id, 'titleKey', n.title_key, 'read', n.read, 'createdAt', n.created_at)), '[]'::jsonb)
      from public.notifications n where n.user_id = v_user),
    'notice', 'own-rows-only; no counterparty data; advisory scores excluded'
  );
end;
$$;

revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated, service_role;

create or replace function public.request_account_deletion()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_now timestamptz := now();
  v_profiles integer;
  v_roles integer;
  v_consents integer;
  v_apps integer;
  v_donations integer;
  v_plans integer;
  v_lists integer;
  v_saves integer;
begin
  v_user := (select auth.uid());
  if v_user is null then
    raise exception 'NO_SESSION' using errcode = '42501';
  end if;

  -- De-identify + archive the profile. The row is kept for the audit trail.
  update public.profiles p
     set display_name = 'deleted-user',
         phone = null,
         city = null,
         deleted_at = v_now,
         updated_at = v_now
   where p.user_id = v_user and p.deleted_at is null;
  get diagnostics v_profiles = row_count;

  update public.user_roles r set revoked_at = v_now
   where r.user_id = v_user and r.revoked_at is null;
  get diagnostics v_roles = row_count;

  update public.consents c set revoked_at = v_now
   where c.user_id = v_user and c.revoked_at is null;
  get diagnostics v_consents = row_count;

  update public.assistance_applications a set deleted_at = v_now, updated_at = v_now
   where a.applicant_id = v_user and a.deleted_at is null;
  get diagnostics v_apps = row_count;

  update public.donations d set deleted_at = v_now, updated_at = v_now
   where d.donor_id = v_user and d.deleted_at is null;
  get diagnostics v_donations = row_count;

  update public.budget_plans bp set deleted_at = v_now, updated_at = v_now
   where bp.owner_id = v_user and bp.deleted_at is null;
  get diagnostics v_plans = row_count;

  update public.checklists cl set deleted_at = v_now, updated_at = v_now
   where cl.owner_id = v_user and cl.deleted_at is null;
  get diagnostics v_lists = row_count;

  -- Saves are not important records: removing them is safe and expected.
  delete from public.saved_items s where s.user_id = v_user;
  get diagnostics v_saves = row_count;

  insert into public.audit_logs (actor_id, actor_kind, action, target, meta, data_origin)
  values (v_user, 'user', 'account.deletion.requested', 'profile:' || v_user::text,
          jsonb_build_object('archived', true, 'hardDelete', false), 'real');

  -- NO purge is scheduled: the retention window is an open human decision.
  return jsonb_build_object(
    'archived', true,
    'hardDelete', false,
    'retentionDays', null,
    'profiles', v_profiles, 'rolesRevoked', v_roles, 'consentsRevoked', v_consents,
    'applicationsArchived', v_apps, 'donationsArchived', v_donations,
    'plansArchived', v_plans, 'checklistsArchived', v_lists, 'savesRemoved', v_saves
  );
end;
$$;

revoke all on function public.request_account_deletion() from public, anon;
grant execute on function public.request_account_deletion() to authenticated, service_role;
