-- AD09.2 — LOCAL enums. These have NO counterpart in azib-contracts and are
-- declared additive. They are structural lifecycles, never policy values:
-- no duration, no quorum, no threshold is encoded here.
create type public.staff_status as enum ('invited', 'active', 'suspended', 'disabled');

create type public.invitation_status as enum ('pending', 'accepted', 'expired', 'revoked');

create type public.access_grant_status as enum ('requested', 'active', 'expired', 'revoked');

create type public.policy_version_status as enum ('draft', 'published', 'superseded');

create type public.login_event_outcome as enum ('success', 'failure');
