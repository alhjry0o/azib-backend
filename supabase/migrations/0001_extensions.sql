-- AD09.2 — extensions + the private schema that holds SECURITY DEFINER helpers.
-- `private` is deliberately NOT exposed through PostgREST.
create schema if not exists extensions;

create extension if not exists pgcrypto with schema extensions;
create extension if not exists pg_trgm with schema extensions;
create extension if not exists unaccent with schema extensions;

-- pgtap is intentionally NOT created here: the test harness creates it (AD09.3).

create schema if not exists private;

revoke all on schema private from public;
grant usage on schema private to authenticated, service_role;
grant usage on schema extensions to authenticated, service_role;

comment on schema private is
  'SECURITY DEFINER helpers. Never expose via [api].schemas or pgrst.db_schemas.';
