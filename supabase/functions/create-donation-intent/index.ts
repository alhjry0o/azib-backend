// An intent is NEVER received money. Contracts validate the amount; the RPC is
// idempotent per (donor, key) so a retry returns the same intent.
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';
import { CreateIntentInput } from '../_shared/layer1-schemas.ts';
import { CreateDonationInputSchema, assertPositiveIntegerAmount } from '../_shared/layer1-contracts.ts';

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
  const parsed = CreateIntentInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;

  const amount = assertPositiveIntegerAmount(input.amount);
  if (!amount.ok) return fail('INVALID_AMOUNT', 400);

  const contract = CreateDonationInputSchema.safeParse({
    donorId: user.userId,
    amount: input.amount,
    note: input.note ?? null,
    programId: input.programId ?? null,
    anonymous: input.anonymous ?? false,
    idempotencyKey: input.idempotencyKey,
  });
  if (!contract.success) return fail('VALIDATION_FAILED', 400);

  const { data, error } = await client.rpc('create_donation_intent', {
    p_program_id: input.programId ?? null,
    p_amount: input.amount,
    p_note: input.note ?? null,
    p_anonymous: input.anonymous ?? false,
    p_idempotency_key: input.idempotencyKey,
  });
  if (error) return fail('INTENT_FAILED', 409, error.code ?? undefined);

  return json({ ok: true, intent: data }, 201);
});
