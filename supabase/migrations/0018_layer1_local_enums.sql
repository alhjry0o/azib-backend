-- P18a.1 — LOCAL layer-1 enums. No counterpart in azib-contracts; declared
-- additive. Structural vocabularies only: no duration, no quota, no threshold.

-- Application roles ONLY. Staff roles live in layer 0 (admin_role) and are
-- granted by the server, never self-declared (routing.hasStaffRole).
create type public.app_role as enum (
  'guest', 'member', 'applicant', 'donor', 'partner_owner', 'ambassador', 'volunteer'
);

-- Deepest-id cascade (ADR-0019). The tree itself is NOT seeded: it is still
-- demo reference data pending human review (open item #29).
create type public.location_level as enum ('governorate', 'district', 'area');

-- Consent kinds captured at sign-up and in the application declarations.
create type public.consent_kind as enum (
  'terms', 'privacy', 'processing', 'verification', 'publication'
);

-- Pseudonymous dedup fingerprints. Raw identity/phone are never stored.
create type public.fingerprint_kind as enum ('identity', 'phone', 'document');

-- Mirrors AppealRecordSchema.status (contracts). Kept local because the
-- contract exposes it inside an object schema, not as a standalone array.
create type public.appeal_record_status as enum ('pending', 'resolved');
