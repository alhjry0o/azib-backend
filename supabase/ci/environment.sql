-- LOCAL / CI BOOTSTRAP — NOT a migration, and NEVER applied to production.
-- The guarded seed refuses to run unless this row exists and says non-production.
-- Keeping it in a separate, explicitly named file is what makes the guard
-- fail-closed: running `seed.sql` alone must refuse.
insert into public.system_settings (key, value, updated_at)
values (
  'environment',
  jsonb_build_object('is_production', 'false', 'allow_seed', 'true'),
  now()
)
on conflict (key) do update
  set value = excluded.value,
      updated_at = now();
