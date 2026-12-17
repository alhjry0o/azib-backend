create extension if not exists pgtap with schema extensions;

create or replace function tests.make_partner(p_owner uuid)
returns uuid language plpgsql as $$
declare v uuid;
begin
  insert into public.partner_businesses (owner_id, display_name, category, status, data_origin)
  values (p_owner, 'Demo Partner', 'hall', 'verified', 'demo') returning id into v;
  return v;
end $$;

create or replace function tests.make_item(p_donor uuid)
returns uuid language plpgsql as $$
declare v uuid;
begin
  insert into public.donated_items (donor_id, title_key, category, status, data_origin)
  values (p_donor, 'marketplace:souk.customItem', 'furniture', 'available', 'demo') returning id into v;
  return v;
end $$;

create or replace function tests.make_wedding(p_organizer uuid)
returns uuid language plpgsql as $$
declare v uuid;
begin
  insert into public.group_weddings (title_key, scheduled_date, capacity, organizer_id, status, data_origin)
  values ('weddings:custom.title', now() + interval '90 days', 8, p_organizer, 'open', 'demo')
  returning id into v;
  insert into public.wedding_participants (group_id, user_id, role, data_origin)
  values (v, p_organizer, 'organizer', 'demo');
  return v;
end $$;

grant execute on all functions in schema tests to authenticated, service_role;

begin;
select plan(1);
select ok(true, 'layer-1 part-2 harness is available');
select * from finish();
rollback;
