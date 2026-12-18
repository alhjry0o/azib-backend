// The beneficiary confirms or disputes. Contracts decide whether the edge is
// legal; the RPC re-checks ownership and mirrors the same guard, then the 0024
// trigger derives the application axis in the SAME transaction (#125 closed).
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';
import { ConfirmReceiptInput } from '../_shared/layer1-schemas.ts';
import {
  assertDisbursementTransition,
  toDisbursementWorkflowStatus,
} from '../_shared/layer1-contracts.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServerEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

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
  const parsed = ConfirmReceiptInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;

  // RLS lets the beneficiary read only their own disbursements.
  const { data: row, error } = await client
    .from('disbursements')
    .select('id, status')
    .eq('id', input.disbursementId)
    .maybeSingle();
  if (error) return fail('LOOKUP_FAILED', 500);
  if (!row) return fail('DISBURSEMENT_NOT_FOUND', 404);

  const allowed = assertDisbursementTransition(
    toDisbursementWorkflowStatus(row.status),
    input.outcome,
    'beneficiary',
  );
  if (!allowed.ok) return fail('INVALID_TRANSITION', 409);
  if (input.outcome === 'disputed' && (input.note ?? '').trim().length === 0) {
    return fail('REASON_REQUIRED', 400);
  }

  const { data, error: rpcError } = await client.rpc('confirm_disbursement_received', {
    p_disbursement_id: input.disbursementId,
    p_outcome: input.outcome,
    p_note: input.note ?? null,
  });
  if (rpcError) return fail('CONFIRM_FAILED', 409, rpcError.code ?? undefined);

  return json({ ok: true, disbursement: data }, 200);
});
