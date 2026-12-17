-- P18a.1 — Realtime requires publication membership, otherwise the server
-- rejects the join with RealtimeDisabledForConfiguration (realtime-js .d.ts).
-- SECRET tables are deliberately NOT published: broadcasting a row the
-- subscriber may not read would defeat the deny-by-default grant.

do $$
declare
  t text;
  tables text[] := array[
    'locations', 'profiles', 'user_roles', 'consents',
    'assistance_programs', 'assistance_applications', 'application_documents',
    'donations', 'disbursements'
  ];
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    create publication supabase_realtime;
  end if;
  foreach t in array tables loop
    execute format('alter publication supabase_realtime add table public.%I', t);
  end loop;
end;
$$;
