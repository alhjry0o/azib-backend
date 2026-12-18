-- P18a.3 — ATOMIC application submit. Edge validates the payload with the
-- contracts schema and computes server HMACs; this function performs every
-- write in ONE transaction so status, reference, documents, assessment,
-- fingerprints and consents can never diverge.
--
-- SECURITY DEFINER is required because status/reference_number are not
-- client-writable (0023). Ownership is re-checked here from auth.uid().
create sequence if not exists public.application_reference_seq;

create or replace function public.submit_application(
  p_program_id uuid,
  p_requested_amount bigint,
  p_notes text,
  p_payload jsonb,
  p_documents jsonb,
  p_evaluation jsonb,
  p_fingerprints jsonb,
  p_consent_version text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_program public.assistance_programs;
  v_application_id uuid;
  v_reference text;
  v_now timestamptz := now();
  v_doc jsonb;
  v_fp jsonb;
  v_publish boolean;
  v_consent jsonb;
  v_documents integer := 0;
begin
  v_user := (select auth.uid());
  if v_user is null then
    raise exception 'NO_SESSION' using errcode = '42501';
  end if;
  if p_payload is null or jsonb_typeof(p_payload) <> 'object' then
    raise exception 'PAYLOAD_REQUIRED' using errcode = '22023';
  end if;
  if p_consent_version is null or length(btrim(p_consent_version)) = 0 then
    raise exception 'CONSENT_VERSION_REQUIRED' using errcode = '22023';
  end if;

  select * into v_program from public.assistance_programs p
  where p.id = p_program_id and p.deleted_at is null;
  if not found then
    raise exception 'PROGRAM_NOT_FOUND' using errcode = '22023';
  end if;
  if v_program.status <> 'open' then
    raise exception 'PROGRAM_NOT_OPEN' using errcode = '22023';
  end if;
  if p_requested_amount < v_program.min_amount or p_requested_amount > v_program.max_amount then
    raise exception 'AMOUNT_OUT_OF_RANGE' using errcode = '22023';
  end if;

  v_reference := 'AZIB-' || to_char(v_now, 'YYYY') || '-' ||
    lpad(nextval('public.application_reference_seq')::text, 6, '0');

  v_publish := coalesce((p_payload -> 'declarations' ->> 'publicationConsent')::boolean, false);
  v_consent := case when v_publish then
    jsonb_build_object('grantedAt', v_now, 'revokedAt', null, 'version', p_consent_version)
  else null end;

  insert into public.assistance_applications (
    applicant_id, program_id, status, appeal_status, disbursement_status,
    requested_amount, currency, notes, reference_number, submitted_at,
    payload, publication_consent, data_origin, created_at, updated_at
  ) values (
    v_user, p_program_id, 'submitted', 'none', 'none',
    p_requested_amount, 'YER', p_notes, v_reference, v_now,
    p_payload, v_consent, 'real', v_now, v_now
  ) returning id into v_application_id;

  for v_doc in select * from jsonb_array_elements(coalesce(p_documents, '[]'::jsonb)) loop
    insert into public.application_documents (
      application_id, kind, file_id, file_name, mime_type, size_bytes, sha256,
      uploaded_at, data_origin, created_at
    ) values (
      v_application_id,
      (v_doc ->> 'kind')::public.application_document_kind,
      v_doc ->> 'file_id',
      v_doc ->> 'file_name',
      v_doc ->> 'mime_type',
      (v_doc ->> 'size_bytes')::bigint,
      v_doc ->> 'sha256',
      v_now, 'real', v_now
    );
    v_documents := v_documents + 1;
  end loop;

  if p_evaluation is not null then
    insert into public.eligibility_assessments (
      application_id, rule_version, advisory, gate_passed, gates, breakdown,
      total_score, band_id, flags, evaluated_at, data_origin, created_at
    ) values (
      v_application_id,
      p_evaluation ->> 'ruleVersion',
      true,
      (p_evaluation ->> 'gatePassed')::boolean,
      coalesce(p_evaluation -> 'gates', '[]'::jsonb),
      coalesce(p_evaluation -> 'breakdown', '[]'::jsonb),
      (p_evaluation ->> 'totalScore')::integer,
      p_evaluation ->> 'bandId',
      coalesce(p_evaluation -> 'flags', '[]'::jsonb),
      v_now, 'real', v_now
    );
  end if;

  for v_fp in select * from jsonb_array_elements(coalesce(p_fingerprints, '[]'::jsonb)) loop
    insert into public.dedup_fingerprints (kind, fingerprint, subject_id, first_seen_at, last_seen_at, data_origin)
    values (
      (v_fp ->> 'kind')::public.fingerprint_kind,
      v_fp ->> 'fingerprint',
      v_user, v_now, v_now, 'real'
    )
    on conflict (kind, fingerprint) do update set last_seen_at = excluded.last_seen_at;
  end loop;

  insert into public.consents (user_id, kind, subject_id, version, granted_at, data_origin)
  values
    (v_user, 'verification', v_application_id, p_consent_version, v_now, 'real'),
    (v_user, 'processing', v_application_id, p_consent_version, v_now, 'real');
  if v_publish then
    insert into public.consents (user_id, kind, subject_id, version, granted_at, data_origin)
    values (v_user, 'publication', v_application_id, p_consent_version, v_now, 'real');
  end if;

  insert into public.audit_logs (actor_id, actor_kind, action, target, meta, data_origin)
  values (
    v_user, 'user', 'application.submitted', 'application:' || v_application_id::text,
    jsonb_build_object('to', 'submitted', 'documents', v_documents), 'real'
  );

  return jsonb_build_object(
    'id', v_application_id,
    'referenceNumber', v_reference,
    'status', 'submitted',
    'submittedAt', v_now,
    'documents', v_documents
  );
end;
$$;

revoke all on function public.submit_application(uuid, bigint, text, jsonb, jsonb, jsonb, jsonb, text)
  from public, anon;
grant execute on function public.submit_application(uuid, bigint, text, jsonb, jsonb, jsonb, jsonb, text)
  to authenticated, service_role;
