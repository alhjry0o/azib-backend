-- P18a.2 — two view classes.
--  my_*     : security_invoker = true, caller-scoped, authenticated only.
--  public_* : OWNER perspective (declared AD09 exception). The DEFINITION is the
--             guard: de-identified, data_origin='real', small counts suppressed
--             via private.small_number_threshold() (generated from contracts).
create view public.my_saves with (security_invoker = true) as
select s.* from public.saved_items s where s.user_id = (select auth.uid());

create view public.my_reports with (security_invoker = true) as
select r.* from public.reports r where r.reporter_id = (select auth.uid());

create view public.my_weddings with (security_invoker = true) as
select g.* from public.group_weddings g
where g.organizer_id = (select auth.uid()) or private.is_wedding_member(g.id);

create view public.my_volunteer_tasks with (security_invoker = true) as
select t.* from public.volunteer_tasks t where private.owns_volunteer_profile(t.volunteer_id);

revoke all on public.my_saves, public.my_reports, public.my_weddings, public.my_volunteer_tasks
from anon, authenticated;
grant select on public.my_saves, public.my_reports, public.my_weddings, public.my_volunteer_tasks
to authenticated;

-- Public browse projections. No owner id, no contact, no notes, no amounts.
create view public.public_offers as
select o.id, o.title_key, o.title, o.category, o.governorate_id,
       o.discount_type, o.discount_percent, o.discount_placeholder, o.valid_until, o.partner_id
from public.partner_offers o
join public.partner_businesses p on p.id = o.partner_id
join public.partner_verifications v on v.partner_id = p.id
where o.data_origin = 'real' and o.deleted_at is null and o.status = 'active'
  and p.data_origin = 'real' and p.deleted_at is null and p.status = 'verified'
  and v.status = 'verified' and (v.valid_until is null or v.valid_until > now());

create view public.public_programs as
select a.id, a.name_key, a.description_key, a.kind, a.min_amount, a.max_amount, a.currency
from public.assistance_programs a
where a.data_origin = 'real' and a.deleted_at is null and a.status = 'open';

create view public.public_articles as
select c.id, c.slug, c.title_key, c.summary_key, c.category, c.reading_minutes, c.reviewed_at
from public.content_articles c
where c.data_origin = 'real' and c.deleted_at is null and c.published_at is not null;

-- Month precision only; no organizer, no member identities (ADR-0050).
create view public.public_weddings as
select g.id, g.title_key, g.title, g.governorate_id, g.district_id, g.status, g.capacity,
       to_char(g.scheduled_date, 'YYYY-MM') as scheduled_month
from public.group_weddings g
where g.data_origin = 'real' and g.deleted_at is null
  and g.status in ('open','planning','agreed');

-- Aggregate cells: suppressed together with their amounts below the threshold.
create view public.public_impact as
with verified_donations as (
  select count(*)::int as n, coalesce(sum(d.amount), 0)::bigint as total
  from public.donations d where d.data_origin = 'real' and d.status = 'verified' and d.deleted_at is null
), confirmed_disbursements as (
  select count(*)::int as n, coalesce(sum(x.amount), 0)::bigint as total
  from public.disbursements x where x.data_origin = 'real' and x.status = 'confirmed'
)
select 'verifiedDonations'::text as metric,
       case when d.n >= private.small_number_threshold() then d.n end as count,
       case when d.n >= private.small_number_threshold() then d.total end as total
from verified_donations d
union all
select 'confirmedDisbursements'::text,
       case when x.n >= private.small_number_threshold() then x.n end,
       case when x.n >= private.small_number_threshold() then x.total end
from confirmed_disbursements x;

revoke all on public.public_offers, public.public_programs, public.public_articles,
  public.public_weddings, public.public_impact from anon, authenticated;
grant select on public.public_offers, public.public_programs, public.public_articles,
  public.public_weddings, public.public_impact to anon, authenticated;
