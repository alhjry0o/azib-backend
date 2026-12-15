create extension if not exists pgtap with schema extensions;
begin;
select plan(5);

-- Literal arrays copied from azib-contracts v0.1.0 (permissions/roles.ts,
-- permissions/catalog.ts, sod/rules.ts, schemas/common.ts). Never invented.
select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.admin_role)) e),
  (select array_agg(x order by x) from unnest(array[
    'super_admin','platform_admin','operations_manager','assistance_reviewer',
    'financial_reviewer','finance_officer','partner_manager','wedding_manager',
    'content_manager','volunteer_manager','customer_support','auditor'
  ]) x),
  'admin_role matches ADMIN_ROLES'
);

select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.module_key)) e),
  (select array_agg(x order by x) from unnest(array[
    'auth','rbac','dashboard','assist','reviews','fin','weddings','partners','souk',
    'jobs','volunteers','cms','users','report','notifications','audit','settings'
  ]) x),
  'module_key matches MODULE_KEYS (17)'
);

select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.sod_action)) e),
  (select array_agg(x order by x) from unnest(array[
    'disbursement.approve','review.cast_vote','export.approve','role.grant'
  ]) x),
  'sod_action matches SOD_ACTIONS'
);

select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.sod_rule_kind)) e),
  (select array_agg(x order by x) from unnest(array[
    'distinct-actors','exclusive-role','two-person','conflict-self','conflict-related'
  ]) x),
  'sod_rule_kind matches the distinct SOD_RULES kinds'
);

select is(
  (select array_agg(e::text order by e::text) from unnest(enum_range(null::public.data_origin)) e),
  array['demo','real'],
  'data_origin matches DataOriginSchema.options'
);

select * from finish();
rollback;
