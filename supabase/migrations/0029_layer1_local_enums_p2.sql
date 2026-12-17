-- P18a.2 — LOCAL enums with no runtime array in azib-contracts. Every value is
-- copied from a repository contract that was sent verbatim. Structural only.
create type public.report_status as enum ('open','reviewing','resolved','dismissed');
create type public.report_target_kind as enum ('offer','souk_item','souk_chat_message','job');
create type public.saved_item_kind as enum ('offer','job','article');
create type public.ambassador_application_status as enum ('pending','approved','rejected');
create type public.ambassador_task_kind as enum ('nominate_partner','activity_photos');
create type public.ambassador_task_status as enum ('assigned','submitted','accepted','rejected');
create type public.partner_verification_status as enum ('pending','verified','rejected','expired');
create type public.souk_request_status as enum ('pending','accepted','rejected','cancelled','handed_over');
create type public.chat_message_status as enum ('visible','reported','removed');
create type public.job_application_status as enum ('submitted','viewed','shortlisted','rejected','hired','withdrawn');
create type public.volunteer_task_kind as enum ('donation_delivery','wedding_coordination','partner_visits');
create type public.volunteer_task_status as enum ('assigned','accepted','declined','completed','reviewed','cancelled');
create type public.wedding_group_role as enum ('organizer','co_organizer','member');
create type public.wedding_member_status as enum ('active','withdrawn','removed');
create type public.wedding_join_request_status as enum ('pending','approved','rejected');
-- Distinct from layer-0 invitation_status: 'declined' here, 'expired' there.
create type public.group_invitation_status as enum ('pending','accepted','declined','revoked');
create type public.wedding_poll_kind as enum ('date','venue','other');
create type public.wedding_poll_status as enum ('open','closed');
create type public.wedding_tie_break_rule as enum ('organizer_vote','option_order');
create type public.wedding_budget_category as enum ('hall','artists','baraa','sound_light','water_drinks','hospitality','organization','clothing','other');
create type public.wedding_split_mode as enum ('equal','weighted','custom');
create type public.wedding_budget_version_status as enum ('draft','adopted','superseded');
create type public.wedding_budget_scope as enum ('shared','individual');
create type public.wedding_service_request_status as enum ('sent','accepted','declined','cancelled');
