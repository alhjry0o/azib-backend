create extension if not exists pgtap with schema extensions;
begin;
select plan(3);

select tests.make_user() as owner \gset
select tests.make_partner(:'owner') as partner \gset

insert into public.partner_offers (partner_id, title_key, discount_percent, status, valid_until, data_origin)
values (:'partner','marketplace:offers.title',10,'active', now() - interval '1 day','real'),
       (:'partner','marketplace:offers.title',10,'active', now() + interval '30 days','real');

select is(
  (public.expire_offers(now()) ->> 'expired')::integer,
  1, 'only the past-due active offer expires'
);
select is(
  (select count(*)::int from public.partner_offers where partner_id = :'partner' and status = 'expired'),
  1, 'the live offer is untouched'
);
select is(
  (public.expire_offers(now()) ->> 'expired')::integer,
  0, 'a second sweep is idempotent'
);

select * from finish();
rollback;
