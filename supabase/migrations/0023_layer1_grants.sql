-- P18a.1 — REVOKE first, then grant explicitly (AD09 ADR-0005).
-- Status columns are protected by COLUMN-LEVEL privileges, not by a trigger:
-- Postgres itself raises 42501, and no session GUC can bypass it.

revoke all on public.locations, public.profiles, public.user_roles, public.consents,
  public.assistance_programs, public.assistance_applications, public.application_documents,
  public.eligibility_assessments, public.dedup_fingerprints, public.donations,
  public.disbursements
from anon, authenticated;

grant select on public.locations to authenticated;

grant select, insert on public.profiles to authenticated;
grant update (display_name, gender, marital_status, city, phone, deleted_at, updated_at)
  on public.profiles to authenticated;

grant select on public.user_roles to authenticated;

grant select, insert on public.consents to authenticated;
grant update (revoked_at) on public.consents to authenticated;

grant select on public.assistance_programs to authenticated;

-- Applicant-editable columns ONLY. status / appeal_status / disbursement_status
-- / reference_number / submitted_at / reviewer_note / decision / info_request
-- are deliberately absent: sensitive transitions go through Edge/RPC only.
grant select on public.assistance_applications to authenticated;
grant insert (applicant_id, program_id, requested_amount, currency, notes, payload,
              publication_consent, data_origin)
on public.assistance_applications to authenticated;
grant update (requested_amount, notes, payload, publication_consent, deleted_at, updated_at)
  on public.assistance_applications to authenticated;

grant select, insert on public.application_documents to authenticated;

-- The donor may create an intent and cancel it before handoff. The transition
-- itself is enforced by a trigger (0025), the column grant just permits it.
grant select on public.donations to authenticated;
grant insert (donor_id, program_id, amount, currency, note, anonymous,
              idempotency_key, data_origin)
on public.donations to authenticated;
grant update (status, note, deleted_at, updated_at) on public.donations to authenticated;

grant select on public.disbursements to authenticated;

-- Server-side only. Even service_role never hard-deletes the audit trail
-- (layer 0); here it owns the application rows it must transition.
grant all on public.locations, public.profiles, public.user_roles, public.consents,
  public.assistance_programs, public.assistance_applications, public.application_documents,
  public.eligibility_assessments, public.dedup_fingerprints, public.donations,
  public.disbursements
to service_role;

grant usage on all sequences in schema public to authenticated, service_role;
