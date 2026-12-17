-- P18a.2 — REVOKE first, then column-level grants. Every workflow STATUS column
-- is excluded from client UPDATE: Postgres raises 42501 before any policy runs.
revoke all on public.notifications, public.content_articles, public.charter_pledges,
  public.saved_items, public.reports, public.partner_businesses, public.partner_verifications,
  public.partner_offers, public.ambassadors, public.ambassador_tasks, public.donated_items,
  public.item_requests, public.souk_messages, public.job_opportunities, public.job_applications,
  public.volunteer_profiles, public.volunteer_tasks, public.group_weddings,
  public.wedding_participants, public.wedding_join_requests, public.wedding_invitations,
  public.wedding_polls, public.wedding_votes, public.wedding_budgets, public.wedding_budget_items,
  public.wedding_shares, public.wedding_agreements, public.wedding_service_requests,
  public.wedding_messages, public.wedding_mutes, public.budget_plans, public.checklists
from anon, authenticated;

grant select, delete on public.notifications to authenticated;
grant insert (user_id, title_key, body_key, type, priority, category, deep_link, body_params, data_origin)
  on public.notifications to authenticated;
grant update (read, updated_at) on public.notifications to authenticated;

grant select on public.content_articles to authenticated;

grant select on public.charter_pledges to authenticated;
grant insert (initiative_key, user_id, clause_keys, data_origin) on public.charter_pledges to authenticated;
grant update (withdrawn_at, name_display_consent, name_display_consented_at, name_display_withdrawn_at, updated_at)
  on public.charter_pledges to authenticated;

grant select, insert, delete on public.saved_items to authenticated;

grant select on public.reports to authenticated;
grant insert (kind, target_id, reporter_id, reason_key, detail, data_origin) on public.reports to authenticated;

grant select on public.partner_businesses to authenticated;
grant insert (owner_id, display_name, category, description, governorate_id, district_id, city,
  contact_phone, whatsapp, image_file_ids, terms_accepted_at, latitude, longitude, data_origin)
  on public.partner_businesses to authenticated;
grant update (display_name, category, description, governorate_id, district_id, city, contact_phone,
  whatsapp, image_file_ids, terms_accepted_at, latitude, longitude, deleted_at, updated_at)
  on public.partner_businesses to authenticated;

grant select on public.partner_verifications to authenticated;
grant insert (partner_id, submitted_by, document_file_ids, data_origin) on public.partner_verifications to authenticated;

grant select on public.partner_offers to authenticated;
grant insert (partner_id, title_key, title, discount_percent, discount_type, discount_value,
  discount_placeholder, audience, products, terms, valid_from, valid_until, image_file_ids,
  category, governorate_id, data_origin) on public.partner_offers to authenticated;
grant update (title_key, title, discount_percent, discount_type, discount_value, discount_placeholder,
  audience, products, terms, valid_from, valid_until, image_file_ids, category, governorate_id,
  review_requested_at, deleted_at, updated_at) on public.partner_offers to authenticated;

grant select on public.ambassadors to authenticated;
grant insert (user_id, governorate_ids, motivation, data_origin) on public.ambassadors to authenticated;
grant update (governorate_ids, motivation, updated_at) on public.ambassadors to authenticated;

grant select on public.ambassador_tasks to authenticated;
grant insert (ambassador_id, kind, governorate_id, title_key, data_origin) on public.ambassador_tasks to authenticated;
grant update (nominated_partner_id, photo_file_ids, submitted_at, updated_at) on public.ambassador_tasks to authenticated;

grant select on public.donated_items to authenticated;
grant insert (donor_id, title_key, title, category, description, condition, governorate_id,
  district_id, delivery_method, image_file_ids, image_fingerprints, estimated_value,
  no_resale_consent_at, data_origin) on public.donated_items to authenticated;
grant update (title_key, title, category, description, condition, governorate_id, district_id,
  delivery_method, image_file_ids, image_fingerprints, estimated_value, no_resale_consent_at,
  deleted_at, updated_at) on public.donated_items to authenticated;

grant select on public.item_requests to authenticated;
grant insert (item_id, requester_id, reason, data_origin) on public.item_requests to authenticated;
grant update (donor_contact_consent, recipient_contact_consent, donor_confirmed_at,
  recipient_confirmed_at, updated_at) on public.item_requests to authenticated;

grant select on public.souk_messages to authenticated;
grant insert (request_id, author_id, text, data_origin) on public.souk_messages to authenticated;
grant update (reported_by, updated_at) on public.souk_messages to authenticated;

grant select on public.job_opportunities to authenticated;
grant insert (title_key, title, partner_id, publisher_id, publisher_name, publisher_terms_accepted_at,
  description, category, governorate_id, district_id, work_type, schedule, salary_min, salary_max,
  requirements, application_method, application_instructions, deadline, data_origin)
  on public.job_opportunities to authenticated;
grant update (title_key, title, description, category, governorate_id, district_id, work_type,
  schedule, salary_min, salary_max, requirements, application_method, application_instructions,
  deadline, deleted_at, updated_at) on public.job_opportunities to authenticated;

grant select on public.job_applications to authenticated;
grant insert (job_id, applicant_id, headline, message, cv_file_id, data_origin) on public.job_applications to authenticated;
grant update (headline, message, cv_file_id, updated_at) on public.job_applications to authenticated;

grant select on public.volunteer_profiles to authenticated;
grant insert (user_id, skill_key, governorate_ids, skills, help_types, availability, note, data_origin)
  on public.volunteer_profiles to authenticated;
grant update (skill_key, governorate_ids, skills, help_types, availability, note, updated_at)
  on public.volunteer_profiles to authenticated;

grant select on public.volunteer_tasks to authenticated;
grant update (accepted_at, declined_at, completed_at, report, updated_at) on public.volunteer_tasks to authenticated;

grant select on public.group_weddings to authenticated;
grant insert (title_key, title, description, description_key, scheduled_date, alternate_date,
  capacity, target_count, max_group_size, organizer_id, governorate_id, district_id, city,
  withdrawal_policy_version, data_origin) on public.group_weddings to authenticated;
grant update (title_key, title, description, description_key, scheduled_date, alternate_date,
  capacity, target_count, max_group_size, governorate_id, district_id, city, deleted_at, updated_at)
  on public.group_weddings to authenticated;

grant select on public.wedding_participants to authenticated;
grant insert (group_id, user_id, role, display_name_consent, data_origin) on public.wedding_participants to authenticated;
grant update (display_name_consent, withdrawn_at, updated_at) on public.wedding_participants to authenticated;

grant select on public.wedding_join_requests to authenticated;
grant insert (group_id, user_id, message, display_name_consent, data_origin) on public.wedding_join_requests to authenticated;

grant select on public.wedding_invitations to authenticated;
grant insert (group_id, inviter_id, invitee_id, data_origin) on public.wedding_invitations to authenticated;
grant update (status, updated_at) on public.wedding_invitations to authenticated;

grant select on public.wedding_polls to authenticated;
grant insert (group_id, question_key, kind, options, deadline, quorum_percent, tie_break, created_by_id, data_origin)
  on public.wedding_polls to authenticated;

grant select on public.wedding_votes to authenticated;
grant insert (poll_id, user_id, option_id, data_origin) on public.wedding_votes to authenticated;
grant update (option_id, cast_at, updated_at) on public.wedding_votes to authenticated;

grant select on public.wedding_budgets to authenticated;
grant insert (group_id, version, split_mode, weights, custom_shares, data_origin) on public.wedding_budgets to authenticated;
grant update (split_mode, weights, custom_shares, updated_at) on public.wedding_budgets to authenticated;

grant select, delete on public.wedding_budget_items to authenticated;
grant insert (version_id, group_id, category, label_key, amount, scope, member_id, offer_id, data_origin)
  on public.wedding_budget_items to authenticated;

grant select on public.wedding_shares to authenticated;
grant insert (version_id, user_id, approved, approved_at, data_origin) on public.wedding_shares to authenticated;
grant update (approved, approved_at, updated_at) on public.wedding_shares to authenticated;

grant select on public.wedding_agreements to authenticated;
grant insert (group_id, version_id, summary_key, data_origin) on public.wedding_agreements to authenticated;
grant update (acknowledgements, updated_at) on public.wedding_agreements to authenticated;

grant select on public.wedding_service_requests to authenticated;
grant insert (group_id, partner_id, category_key, message, data_origin) on public.wedding_service_requests to authenticated;
grant update (reply, decided_at, updated_at) on public.wedding_service_requests to authenticated;

grant select on public.wedding_messages to authenticated;
grant insert (group_id, author_id, text, data_origin) on public.wedding_messages to authenticated;
grant update (reported_by, updated_at) on public.wedding_messages to authenticated;

grant select, insert, delete on public.wedding_mutes to authenticated;
grant update (until, updated_at) on public.wedding_mutes to authenticated;

grant select, insert, delete on public.budget_plans to authenticated;
grant update (name, lines, saved_amount, target_date, updated_at) on public.budget_plans to authenticated;
grant select, insert, delete on public.checklists to authenticated;
grant update (title_key, items, updated_at) on public.checklists to authenticated;

grant all on public.notifications, public.content_articles, public.charter_pledges,
  public.saved_items, public.reports, public.partner_businesses, public.partner_verifications,
  public.partner_offers, public.ambassadors, public.ambassador_tasks, public.donated_items,
  public.item_requests, public.souk_messages, public.job_opportunities, public.job_applications,
  public.volunteer_profiles, public.volunteer_tasks, public.group_weddings,
  public.wedding_participants, public.wedding_join_requests, public.wedding_invitations,
  public.wedding_polls, public.wedding_votes, public.wedding_budgets, public.wedding_budget_items,
  public.wedding_shares, public.wedding_agreements, public.wedding_service_requests,
  public.wedding_messages, public.wedding_mutes, public.budget_plans, public.checklists
to service_role;
grant usage on all sequences in schema public to authenticated, service_role;
