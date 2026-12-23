-- P19.1 — automated PII leak scan over every PUBLIC projection.
-- Forbidden = identity/contact/financial/reference/owner columns.
create extension if not exists pgtap with schema extensions;
begin;
select plan(8);

create temp table public_views (name text primary key) on commit drop;
insert into public_views values
  ('public_offers'),('public_programs'),('public_articles'),
  ('public_weddings'),('public_impact'),('public_settings');

select is(
  (select count(*)::int from information_schema.views v
    join public_views p on p.name = v.table_name
   where v.table_schema='public'),
  6, 'all six public projections exist');

select is(
  (select count(*)::int from information_schema.columns c
    join public_views p on p.name = c.table_name
   where c.table_schema='public'
     and c.column_name in (
       'phone','contact_phone','whatsapp','email','national_id','identity_hash','phone_hash',
       'income','monthly_income','salary_min','salary_max','requested_amount','reference_number',
       'applicant_id','donor_id','owner_id','organizer_id','publisher_id','reporter_id','author_id',
       'user_id','cv_file_id','sha256','fingerprint','payload','notes','note'
     )),
  0, 'no public projection exposes a forbidden PII/financial/owner column');

select tests.make_user() as owner_uid \gset
select tests.make_partner(:'owner_uid') as partner_id \gset
insert into public.partner_verifications (partner_id, submitted_by, status, valid_until, data_origin)
values (:'partner_id', :'owner_uid', 'verified', now() + interval '30 days', 'real');
update public.partner_businesses set data_origin='real', status='verified' where id = :'partner_id';
insert into public.partner_offers (partner_id, title_key, discount_percent, status, data_origin)
values (:'partner_id','marketplace:offers.title',10,'active','real'),
       (:'partner_id','marketplace:offers.title',10,'active','demo'),
       (:'partner_id','marketplace:offers.title',10,'draft','real');

select is((select count(*)::int from public.public_offers), 1,
  'public_offers exposes exactly the real+active+verified offer (demo and draft excluded)');

select is(
  (select count(*)::int from public.public_offers o
    left join public.partner_offers po on po.id = o.id
   where po.status <> 'active' or po.data_origin <> 'real'),
  0, 'every public_offers row is real and active');

insert into public.content_articles (slug, title_key, body_key, data_origin, published_at)
values ('pii-published','learn:t','learn:b','real', now()),
       ('pii-unpublished','learn:t','learn:b','real', null);
select is(
  (select count(*)::int from public.public_articles where slug = 'pii-unpublished'),
  0, 'an unpublished article never reaches public_articles');

insert into public.group_weddings
  (title_key, scheduled_date, capacity, organizer_id, status, data_origin)
values ('weddings:custom.title', now() + interval '90 days', 8, :'owner_uid', 'open', 'real');
select is(
  (select count(*)::int from public.public_weddings
    where scheduled_month !~ '^[0-9]{4}-[0-9]{2}$'),
  0, 'public_weddings exposes MONTH precision only, never a day');

select is_empty(
  $$ select * from public.public_impact where count is not null $$,
  'small aggregates stay suppressed below the contracts threshold');

select is(
  (select count(*)::int from information_schema.role_table_grants
    where table_schema='public' and grantee='anon' and table_name='public_settings'),
  0, 'public_settings is never exposed to anon');

select * from finish();
rollback;
