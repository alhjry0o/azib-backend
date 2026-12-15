create extension if not exists pgtap with schema extensions;
begin;
select plan(4);

-- Owner decision: seven days, expressed as a changeable SERVER policy.
-- Migration 0014 already created staff_invitation v1 and the active setting.

select is(private.staff_invitation_ttl_days(), 7, 'the seeded policy resolves to seven days');

select tests.bootstrap_admin() as admin \gset

-- A client-supplied expires_at is overridden by the server policy.
insert into public.staff_invitations
  (email, invited_by, role_id, token_hash, expires_at, created_at)
values ('ttl@example.invalid', :'admin', 'customer_support', 'hash-7',
        now() + interval '999 days', now());

select is(
  (select (expires_at - created_at)::interval from public.staff_invitations
    where email = 'ttl@example.invalid'),
  interval '7 days',
  'the invitation expires exactly seven days after creation, ignoring the client value'
);

-- Future change: publish a new policy version and repoint the active value.
insert into public.policy_versions (key, version, status, value, published_at)
values ('staff_invitation', 2, 'published', '{"ttlDays":14}'::jsonb, now());
update public.system_settings s
   set value = '{"ttlDays":14}'::jsonb,
       active_policy_version_id = (select id from public.policy_versions
                                    where key = 'staff_invitation' and version = 2)
 where s.key = 'staff_invitation';

select is(private.staff_invitation_ttl_days(), 14, 'the policy is changeable without a code change');

insert into public.staff_invitations
  (email, invited_by, role_id, token_hash, expires_at, created_at)
values ('ttl2@example.invalid', :'admin', 'customer_support', 'hash-14', now(), now());

select is(
  (select (expires_at - created_at)::interval from public.staff_invitations
    where email = 'ttl2@example.invalid'),
  interval '14 days',
  'a new invitation follows the updated policy'
);

select * from finish();
rollback;
