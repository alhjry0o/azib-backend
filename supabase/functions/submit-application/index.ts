// Atomic submit. Contracts validate the payload and produce the ADVISORY score;
// server HMACs replace the client-side descriptive fingerprints (#51); ONE SQL
// RPC performs every write so nothing can diverge.
//
// PRIVACY: identityNumber / phoneNumber are TRANSIENT. They are never stored,
// never logged, and never returned. Only their HMACs are persisted.
import { hasServiceEnv, serviceClient, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { hasPepper, hmacHex } from '../_shared/hmac.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';
import { SubmitApplicationInput } from '../_shared/layer1-schemas.ts';
import {
  ApplicationPayloadSchema,
  RULES_V1,
  scoreApplication,
} from '../_shared/layer1-contracts.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServiceEnv()) return fail('SERVER_NOT_CONFIGURED', 503);
  if (!hasPepper()) return fail('PSEUDONYMISATION_NOT_CONFIGURED', 503);
  
  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);
  const client = userClient(token);
  const user = await resolveAppUser(client);
  if (!user) return fail('NO_SESSION', 401);

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return fail('INVALID_JSON', 400);
  }
  const parsed = SubmitApplicationInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;

  const payloadParsed = ApplicationPayloadSchema.safeParse(input.payload);
  if (!payloadParsed.success) return fail('PAYLOAD_INVALID', 400);

  const identityHmac = await hmacHex('identity', input.identityNumber);
  const phoneHmac = await hmacHex('phone', input.phoneNumber);
  if (identityHmac === null || phoneHmac === null) {
    return fail('PSEUDONYMISATION_NOT_CONFIGURED', 503);
  }

  const documents = [];
  for (const doc of input.documents) {
    const fingerprint = await hmacHex('document', doc.sha256);
    if (fingerprint === null) return fail('PSEUDONYMISATION_NOT_CONFIGURED', 503);
    documents.push({ ...doc, fingerprint });
  }

  // Server-side payload: the client's descriptive hashes are REPLACED.
  const payload = {
    ...payloadParsed.data,
    applicant: {
      ...payloadParsed.data.applicant,
      identityHash: identityHmac,
      phoneHash: phoneHmac,
    },
    documents: documents.map((d) => ({
      id: d.fileId,
      kind: d.kind,
      fileId: d.fileId,
      fileName: d.fileName,
      mimeType: d.mimeType,
      size: d.sizeBytes,
      sha256: d.fingerprint,
      uploadedAt: new Date().toISOString(),
    })),
  };

  // Dedup signals are read with the service client: clients hold no grant on
  // dedup_fingerprints. Only booleans/counts leave this boundary.
  const admin = serviceClient();
  const probes = [identityHmac, phoneHmac, ...documents.map((d) => d.fingerprint)];
  const { data: hits, error: hitError } = await admin
    .from('dedup_fingerprints')
    .select('kind, fingerprint, subject_id')
    .in('fingerprint', probes);
  if (hitError) return fail('DEDUP_LOOKUP_FAILED', 500);

  const rows = hits ?? [];
  const byOthers = (kind: string, fp: string) =>
    rows.some((r: { kind: string; fingerprint: string; subject_id: string }) =>
      r.kind === kind && r.fingerprint === fp && r.subject_id !== user.userId);

  const { data: prior, error: priorError } = await admin
    .from('assistance_applications')
    .select('id, status, submitted_at')
    .eq('applicant_id', user.userId);
  if (priorError) return fail('PRIOR_LOOKUP_FAILED', 500);

  const priorRows = prior ?? [];
  const windowMs = RULES_V1.thresholds.rapidResubmissionWindowDays * 86400000;
  const nowMs = Date.now();
  const recent = priorRows.filter((r: { submitted_at: string | null }) =>
    r.submitted_at !== null && nowMs - Date.parse(r.submitted_at) <= windowMs).length;
  const priorAssistanceCount = priorRows.filter((r: { status: string }) =>
    r.status === 'approved' || r.status === 'closed').length;

  const evaluation = scoreApplication(
    {
      payload,
      requestedAmount: input.requestedAmount,
      priorAssistanceCount,
      signals: {
        identityDuplicate: byOthers('identity', identityHmac),
        phoneDuplicate: byOthers('phone', phoneHmac),
        documentReused: documents.some((d) => byOthers('document', d.fingerprint)),
        recentSubmissionCount: recent,
      },
      now: new Date(),
    },
    RULES_V1,
  );

  const { data, error } = await client.rpc('submit_application', {
    p_program_id: input.programId,
    p_requested_amount: input.requestedAmount,
    p_notes: input.notes ?? null,
    p_payload: payload,
    p_documents: documents.map((d) => ({
      kind: d.kind,
      file_id: d.fileId,
      file_name: d.fileName,
      mime_type: d.mimeType,
      size_bytes: d.sizeBytes,
      sha256: d.fingerprint,
    })),
    p_evaluation: {
      ruleVersion: evaluation.ruleVersion,
      gatePassed: evaluation.gatePassed,
      gates: evaluation.gates,
      breakdown: evaluation.breakdown,
      totalScore: evaluation.totalScore,
      bandId: evaluation.bandId,
      flags: evaluation.flags,
    },
    p_fingerprints: [
      { kind: 'identity', fingerprint: identityHmac },
      { kind: 'phone', fingerprint: phoneHmac },
      ...documents.map((d) => ({ kind: 'document', fingerprint: d.fingerprint })),
    ],
    p_consent_version: input.consentVersion,
  });
  if (error) return fail('SUBMIT_FAILED', 409, error.code ?? undefined);

  // The score is NEVER returned to the applicant (scoreVisibility: 'hidden').
  return json({ ok: true, application: data }, 201);
});
