// SKELETON — Not Connected. No licensed provider exists, so this function
// refuses honestly. The signature check and the replay guard are REAL and
// unit-reachable: they run before any state change once a secret is configured.
//
// No user JWT is involved: a provider calls this with its own signature. The
// service client is used WITHOUT forwarding any caller Authorization header.
import { hasServiceEnv, serviceClient } from '../_shared/clients.ts';
import { hmacHex, timingSafeEqual } from '../_shared/hmac.ts';
import { fail, json, methodNotAllowed } from '../_shared/http.ts';
import { WebhookInput } from '../_shared/layer1-schemas.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();

  const secret = Deno.env.get('AZIB_PAYMENT_WEBHOOK_SECRET') ?? '';
  const provider = Deno.env.get('AZIB_PAYMENT_PROVIDER') ?? '';
  if (secret.length < 32 || provider.length === 0) {
    // Declared, not simulated: no provider, no verification, no receipt.
    return fail('PAYMENT_PROVIDER_NOT_CONNECTED', 503);
  }
  if (!hasServiceEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const raw = await req.text();
  const signature = req.headers.get('x-azib-signature') ?? '';
  const expected = await hmacHex('webhook', raw);
  if (expected === null || !timingSafeEqual(signature, expected)) {
    return fail('SIGNATURE_INVALID', 401);
  }

  let body: unknown;
  try {
    body = JSON.parse(raw);
  } catch {
    return fail('INVALID_JSON', 400);
  }
  const parsed = WebhookInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;
  if (input.provider !== provider) return fail('PROVIDER_MISMATCH', 400);

  const payloadHash = await hmacHex('webhook-payload', raw);
  if (payloadHash === null) return fail('SERVER_NOT_CONFIGURED', 503);

  const admin = serviceClient();
  const { data: fresh, error: replayError } = await admin.rpc('record_webhook_event', {
    p_provider: input.provider,
    p_event_id: input.eventId,
    p_payload_hash: payloadHash,
  });
  if (replayError) return fail('REPLAY_GUARD_FAILED', 500);
  if (fresh !== true) return json({ ok: true, replayed: true }, 200);

  // Provider confirmation is recorded, but 'verified' is a FINANCE decision
  // made by an authorized human — never by a webhook.
  const nextStatus = input.outcome === 'confirmed' ? 'provider_confirmed' : 'declined';
  const { error: updateError } = await admin
    .from('donations')
    .update({ status: nextStatus, provider_reference: input.providerReference })
    .eq('id', input.donationId)
    .in('status', ['provider_pending', 'intent_created']);
  if (updateError) return fail('DONATION_UPDATE_FAILED', 409);

  await admin.from('audit_logs').insert({
    actor_id: null,
    actor_kind: 'system',
    action: `donation.${nextStatus}`,
    target: `donation:${input.donationId}`,
    meta: { provider: input.provider, event_id: input.eventId },
    data_origin: 'real',
  });

  return json({ ok: true, replayed: false, status: nextStatus }, 200);
});
