create extension if not exists pgtap with schema extensions;
begin;
select plan(6);

select tests.make_user() as owner \gset
select tests.make_partner(:'owner') as partner \gset
insert into public.partner_verifications (partner_id, submitted_by, status, valid_until, data_origin)
values (:'partner', :'owner', 'verified', now() + interval '30 days', 'real');
update public.partner_businesses set data_origin='real' where id = :'partner';
insert into public.partner_offers (partner_id, title_key, discount_percent, status, data_origin)
values (:'partner','marketplace:offers.title',10,'active','real'),
       (:'partner','marketplace:offers.title',10,'active','demo');

select isnt_empty($$ select * from public.public_offers $$, 'a verified real active offer is public');
select is((select count(*)::int from public.public_offers), 1, 'demo offers never reach the public view');
select is_empty($$ select * from public.public_impact where count is not null $$,
  'small aggregates are suppressed below the contracts threshold');
select ok((select private.small_number_threshold() > 0), 'the threshold comes from the contracts generator');
select tests.make_wedding(:'owner') as wedding \gset
select tests.as_user(:'owner','aal1');
select isnt_empty(format($f$ select * from public.my_weddings where id = %L $f$, :'wedding'),
'my_weddings resolves for the caller');
select tests.as_superuser();

select is((select count(*)::int from information_schema.role_table_grants
  where table_schema='public' and grantee='anon' and table_name='public_settings'),
  0, 'public_settings is not exposed to anon');

select * from finish();
rollback;
