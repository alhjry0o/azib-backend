-- P18a.2 — owner-scoped RLS, NO aal2 (app users hold aal1). Staff paths go
-- through private.has_permission, which checks aal2 internally.
do $$
declare t text; tables text[] := array[
  'notifications','content_articles','charter_pledges','saved_items','reports',
  'partner_businesses','partner_verifications','partner_offers','ambassadors','ambassador_tasks',
  'donated_items','item_requests','souk_messages',
  'job_opportunities','job_applications','volunteer_profiles','volunteer_tasks',
  'group_weddings','wedding_participants','wedding_join_requests','wedding_invitations',
  'wedding_polls','wedding_votes','wedding_budgets','wedding_budget_items','wedding_shares',
  'wedding_agreements','wedding_service_requests','wedding_messages','wedding_mutes',
  'budget_plans','checklists'];
begin
  foreach t in array tables loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

create policy notifications_owner on public.notifications
  as permissive for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy content_read_published on public.content_articles
  as permissive for select to authenticated
  using (published_at is not null and deleted_at is null);

create policy charter_owner on public.charter_pledges
  as permissive for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy saved_owner on public.saved_items
  as permissive for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy reports_reporter_read on public.reports
  as permissive for select to authenticated
  using (reporter_id = (select auth.uid()));
create policy reports_reporter_insert on public.reports
  as permissive for insert to authenticated
  with check (reporter_id = (select auth.uid()) and status = 'open');
create policy reports_staff_read on public.reports
  as permissive for select to authenticated
  using (private.has_permission('souk.report.read') or private.has_permission('jobs.report.read')
         or private.has_permission('partners.offer.read'));

create policy partners_owner on public.partner_businesses
  as permissive for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy partners_staff_read on public.partner_businesses
  as permissive for select to authenticated
  using (private.has_permission('partners.partner.read'));

create policy verifications_owner_read on public.partner_verifications
  as permissive for select to authenticated
  using (private.owns_partner(partner_id));
create policy verifications_owner_insert on public.partner_verifications
  as permissive for insert to authenticated
  with check (private.owns_partner(partner_id) and submitted_by = (select auth.uid()) and status = 'pending');
create policy verifications_staff on public.partner_verifications
  as permissive for select to authenticated
  using (private.has_permission('partners.verification.read'));

create policy offers_owner on public.partner_offers
  as permissive for all to authenticated
  using (private.owns_partner(partner_id)) with check (private.owns_partner(partner_id));
create policy offers_staff_read on public.partner_offers
  as permissive for select to authenticated
  using (private.has_permission('partners.offer.read'));

create policy ambassadors_owner on public.ambassadors
  as permissive for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy ambassador_tasks_owner on public.ambassador_tasks
  as permissive for all to authenticated
  using (private.owns_ambassador(ambassador_id)) with check (private.owns_ambassador(ambassador_id));

create policy souk_items_owner on public.donated_items
  as permissive for all to authenticated
  using (donor_id = (select auth.uid())) with check (donor_id = (select auth.uid()));
create policy souk_items_browse on public.donated_items
  as permissive for select to authenticated
  using (status = 'available' and deleted_at is null);

create policy item_requests_party on public.item_requests
  as permissive for select to authenticated
  using (requester_id = (select auth.uid()) or private.owns_souk_item(item_id));
create policy item_requests_insert on public.item_requests
  as permissive for insert to authenticated
  with check (requester_id = (select auth.uid()) and status = 'pending');
create policy item_requests_party_update on public.item_requests
  as permissive for update to authenticated
  using (requester_id = (select auth.uid()) or private.owns_souk_item(item_id))
  with check (requester_id = (select auth.uid()) or private.owns_souk_item(item_id));

create policy souk_messages_party on public.souk_messages
  as permissive for select to authenticated
  using (private.souk_request_party(request_id));
create policy souk_messages_insert on public.souk_messages
  as permissive for insert to authenticated
  with check (author_id = (select auth.uid()) and private.souk_request_party(request_id));

create policy jobs_publisher on public.job_opportunities
  as permissive for all to authenticated
  using (publisher_id = (select auth.uid())) with check (publisher_id = (select auth.uid()));
create policy jobs_browse on public.job_opportunities
  as permissive for select to authenticated
  using (status = 'open' and deleted_at is null);

create policy job_apps_applicant on public.job_applications
  as permissive for select to authenticated
  using (applicant_id = (select auth.uid()));
create policy job_apps_employer on public.job_applications
  as permissive for select to authenticated
  using (private.owns_job(job_id));
create policy job_apps_insert on public.job_applications
  as permissive for insert to authenticated
  with check (applicant_id = (select auth.uid()) and status = 'submitted');
create policy job_apps_applicant_update on public.job_applications
  as permissive for update to authenticated
  using (applicant_id = (select auth.uid())) with check (applicant_id = (select auth.uid()));

create policy volunteer_profiles_owner on public.volunteer_profiles
  as permissive for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy volunteer_tasks_owner on public.volunteer_tasks
  as permissive for all to authenticated
  using (private.owns_volunteer_profile(volunteer_id))
  with check (private.owns_volunteer_profile(volunteer_id));

create policy weddings_organizer on public.group_weddings
  as permissive for all to authenticated
  using (organizer_id = (select auth.uid())) with check (organizer_id = (select auth.uid()));
create policy weddings_member_read on public.group_weddings
  as permissive for select to authenticated
  using (private.is_wedding_member(id));
create policy weddings_browse on public.group_weddings
  as permissive for select to authenticated
  using (status in ('open','planning','agreed') and deleted_at is null);

create policy participants_member_read on public.wedding_participants
  as permissive for select to authenticated
  using (private.is_wedding_member(group_id));
create policy participants_self_write on public.wedding_participants
  as permissive for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy participants_organizer_insert on public.wedding_participants
  as permissive for insert to authenticated
with check (private.wedding_can_edit(group_id));

create policy join_requests_read on public.wedding_join_requests
  as permissive for select to authenticated
  using (user_id = (select auth.uid()) or private.wedding_can_edit(group_id));
create policy join_requests_insert on public.wedding_join_requests
  as permissive for insert to authenticated
  with check (user_id = (select auth.uid()) and status = 'pending');

create policy invitations_read on public.wedding_invitations
  as permissive for select to authenticated
  using (invitee_id = (select auth.uid()) or inviter_id = (select auth.uid()));
create policy invitations_insert on public.wedding_invitations
  as permissive for insert to authenticated
  with check (inviter_id = (select auth.uid()) and private.wedding_can_edit(group_id));
create policy invitations_invitee_update on public.wedding_invitations
  as permissive for update to authenticated
  using (invitee_id = (select auth.uid())) with check (invitee_id = (select auth.uid()));

create policy polls_member_read on public.wedding_polls
  as permissive for select to authenticated using (private.is_wedding_member(group_id));
create policy polls_organizer_write on public.wedding_polls
  as permissive for insert to authenticated
  with check (created_by_id = (select auth.uid()) and private.wedding_can_edit(group_id));

create policy votes_member_read on public.wedding_votes
  as permissive for select to authenticated
  using (exists (select 1 from public.wedding_polls p
                 where p.id = poll_id and private.is_wedding_member(p.group_id)));
create policy votes_self on public.wedding_votes
  as permissive for insert to authenticated
  with check (user_id = (select auth.uid())
              and exists (select 1 from public.wedding_polls p
                          where p.id = poll_id and private.is_wedding_member(p.group_id)));
create policy votes_self_update on public.wedding_votes
  as permissive for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy budgets_member_read on public.wedding_budgets
  as permissive for select to authenticated using (private.is_wedding_member(group_id));
create policy budgets_editor_write on public.wedding_budgets
  as permissive for insert to authenticated with check (private.wedding_can_edit(group_id));
create policy budgets_editor_update on public.wedding_budgets
  as permissive for update to authenticated
  using (private.wedding_can_edit(group_id)) with check (private.wedding_can_edit(group_id));

create policy budget_items_member_read on public.wedding_budget_items
  as permissive for select to authenticated using (private.is_wedding_member(group_id));
create policy budget_items_editor on public.wedding_budget_items
  as permissive for insert to authenticated with check (private.wedding_can_edit(group_id));
create policy budget_items_editor_delete on public.wedding_budget_items
  as permissive for delete to authenticated using (private.wedding_can_edit(group_id));

create policy shares_member_read on public.wedding_shares
  as permissive for select to authenticated
  using (exists (select 1 from public.wedding_budgets b
                 where b.id = version_id and private.is_wedding_member(b.group_id)));
create policy shares_self on public.wedding_shares
  as permissive for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.wedding_budgets b
      where b.id = version_id and private.is_wedding_member(b.group_id)
    )
  );
create policy shares_self_update on public.wedding_shares
  as permissive for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy agreements_member_read on public.wedding_agreements
  as permissive for select to authenticated using (private.is_wedding_member(group_id));
create policy agreements_editor_insert on public.wedding_agreements
  as permissive for insert to authenticated with check (private.wedding_can_edit(group_id));
create policy agreements_member_update on public.wedding_agreements
  as permissive for update to authenticated
  using (private.is_wedding_member(group_id)) with check (private.is_wedding_member(group_id));

create policy service_requests_member_read on public.wedding_service_requests
  as permissive for select to authenticated using (private.is_wedding_member(group_id));
create policy service_requests_editor_insert on public.wedding_service_requests
  as permissive for insert to authenticated with check (private.wedding_can_edit(group_id));
create policy service_requests_partner_update on public.wedding_service_requests
  as permissive for update to authenticated
  using (private.owns_partner(partner_id) or private.wedding_can_edit(group_id))
  with check (private.owns_partner(partner_id) or private.wedding_can_edit(group_id));

create policy wedding_messages_member on public.wedding_messages
  as permissive for select to authenticated using (private.is_wedding_member(group_id));
create policy wedding_messages_insert on public.wedding_messages
  as permissive for insert to authenticated
  with check (author_id = (select auth.uid()) and private.is_wedding_member(group_id));

create policy mutes_organizer on public.wedding_mutes
  as permissive for all to authenticated
  using (private.wedding_can_edit(group_id)) with check (private.wedding_can_edit(group_id));

create policy budget_plans_owner on public.budget_plans
  as permissive for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy checklists_owner on public.checklists
  as permissive for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
