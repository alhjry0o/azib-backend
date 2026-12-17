create extension if not exists pgtap with schema extensions;
begin;
select plan(17);
-- Literal arrays copied from azib-contracts v0.1.0 schemas. Never invented.
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.partner_status)) e),
 (select array_agg(x order by x) from unnest(array['draft','verified','suspended','pending_verification','rejected','expired']) x),'partner_status');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.offer_status)) e),
 (select array_agg(x order by x) from unnest(array['draft','active','expired','in_review','approved','rejected','cancelled']) x),'offer_status');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.offer_discount_type)) e),
 (select array_agg(x order by x) from unnest(array['percent','fixed','gift','service']) x),'offer_discount_type');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.offer_audience)) e),
 (select array_agg(x order by x) from unnest(array['everyone','beneficiaries','engaged']) x),'offer_audience');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.souk_status)) e),
 (select array_agg(x order by x) from unnest(array['available','reserved','claimed','draft','pending_review','handed_over','withdrawn','expired','rejected']) x),'souk_status');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.souk_condition)) e),
 (select array_agg(x order by x) from unnest(array['new','good','acceptable']) x),'souk_condition');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.souk_delivery_method)) e),
 (select array_agg(x order by x) from unnest(array['self_pickup','donor_delivers','volunteer_help']) x),'souk_delivery_method');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.job_status)) e),
 (select array_agg(x order by x) from unnest(array['draft','open','closed','pending_review','expired','rejected']) x),'job_status');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.job_work_type)) e),
 (select array_agg(x order by x) from unnest(array['daily','professional','freelance','internship']) x),'job_work_type');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.job_schedule)) e),
 (select array_agg(x order by x) from unnest(array['full_time','part_time','shifts','flexible']) x),'job_schedule');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.job_application_method)) e),
 (select array_agg(x order by x) from unnest(array['in_app','external_instructions']) x),'job_application_method');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.volunteer_status)) e),
 (select array_agg(x order by x) from unnest(array['active','inactive']) x),'volunteer_status');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.volunteer_help_type)) e),
 (select array_agg(x order by x) from unnest(array['donation_delivery','wedding_coordination','partner_visits']) x),'volunteer_help_type');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.wedding_status)) e),
 (select array_agg(x order by x) from unnest(array['draft','open','closed','completed','planning','agreed','cancelled']) x),'wedding_status');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.notification_priority)) e),
 (select array_agg(x order by x) from unnest(array['low','normal','high','urgent']) x),'notification_priority');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.plan_category)) e),
 (select array_agg(x order by x) from unnest(array['mahr','housing','furniture','appliances','clothing','gold','ceremony','photography','hospitality','extra']) x),'plan_category');
select is((select array_agg(e::text order by e::text) from unnest(enum_range(null::public.checklist_item_state)) e),
 (select array_agg(x order by x) from unnest(array['purchased','available','needed','optional']) x),'checklist_item_state');
select * from finish();
rollback;
