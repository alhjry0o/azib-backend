create extension if not exists pgtap with schema extensions;
begin;
select plan(8);

select tests.make_user() as owner \gset
select tests.make_user() as stranger \gset
select tests.make_partner(:'owner') as partner \gset
select tests.make_item(:'owner') as item \gset
select tests.make_wedding(:'owner') as wedding \gset

insert into public.budget_plans (owner_id, name, data_origin) values (:'owner','Mine','demo');
insert into public.budget_plans (owner_id, name, data_origin) values (:'stranger','Theirs','demo');

select tests.as_user(:'owner', 'aal1');

select isnt_empty($$ select * from public.budget_plans where name='Mine' $$,
  'an aal1 owner reads its own plan');
select is_empty($$ select * from public.budget_plans where name='Theirs' $$,
  'the same owner cannot read another user plan');
select isnt_empty(format($f$ select * from public.partner_businesses where id=%L $f$, :'partner'),
  'the owner reads its own partner');
select isnt_empty(format($f$ select * from public.wedding_participants where group_id=%L $f$, :'wedding'),
  'a member reads its own group participants without 42P17');

select tests.as_user(:'stranger', 'aal1');
select is_empty(format($f$ select * from public.partner_businesses where id=%L $f$, :'partner'),
  'a stranger cannot read another partner private row');
select is_empty(format($f$ select * from public.wedding_participants where group_id=%L $f$, :'wedding'),
  'a non-member reads no participants');
select is_empty($$ select * from public.budget_plans where name='Mine' $$,
  'a stranger cannot read the owner plan');
select is(private.has_permission('partners.partner.read'), false,
  'a layer-1 aal1 session cannot use a staff policy path');

select tests.as_superuser();
select * from finish();
rollback;
