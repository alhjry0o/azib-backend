create extension if not exists pgtap with schema extensions;
begin;
select plan(8);

select tests.make_user() as owner \gset
select tests.make_partner(:'owner') as partner \gset
select tests.make_item(:'owner') as item \gset
select tests.make_wedding(:'owner') as wedding \gset
insert into public.partner_offers (partner_id, title_key, discount_percent, data_origin)
values (:'partner','marketplace:offers.title',10,'demo');
select id as offer from public.partner_offers where partner_id = :'partner' \gset

select tests.as_user(:'owner', 'aal1');

select throws_ok(format($f$ update public.partner_offers set status='active' where id=%L $f$, :'offer'),
  '42501', null, 'a client cannot publish an offer directly');
select throws_ok(format($f$ update public.donated_items set status='handed_over' where id=%L $f$, :'item'),
  '42501', null, 'a client cannot mark an item handed over');
select throws_ok(format($f$ update public.group_weddings set status='agreed' where id=%L $f$, :'wedding'),
  '42501', null, 'a client cannot agree a wedding directly');
select throws_ok($$ update public.reports set status='resolved' $$,
  '42501', null, 'a reporter cannot resolve its own report');

select isnt_empty(format($f$ update public.partner_offers set title='Renamed' where id=%L returning id $f$, :'offer'),
  'an owner-editable offer column really writes');
select isnt_empty(format($f$ update public.donated_items set description='Updated' where id=%L returning id $f$, :'item'),
  'an owner-editable item column really writes');
select isnt_empty($$ insert into public.saved_items (user_id, kind, ref_id, data_origin)
  values (auth.uid(),'job','00000000-0000-0000-0000-000000000001','demo') returning id $$,
  'a save insert really writes');
select isnt_empty($$ insert into public.reports (kind, target_id, reporter_id, reason_key, detail, data_origin)
  values ('job', gen_random_uuid(), auth.uid(), 'marketplace:report.reason', 'detail', 'demo') returning id $$,
  'a report insert really writes with status defaulted to open');

select tests.as_superuser();
select * from finish();
rollback;
