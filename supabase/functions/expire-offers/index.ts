// System-only sweep. Callable directly and tested directly. SCHEDULING is
// deferred: config.jsonc carries no cron section, so nothing here claims a job.
// Contracts decide the legality of active -> expired for the system actor.
import { hasServiceEnv, serviceClient } from '../_shared/clients.ts';
import { fail, json, methodNotAllowed } from '../_shared/http.ts';
import { ExpireOffersInput } from '../_shared/layer1-schemas.ts';
import { assertOfferTransition } from '../_shared/layer1-contracts.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServiceEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  // A shared cron secret is the only caller identity; no user JWT is accepted.
  const cronSecret = Deno.env.get('AZIB_CRON_SECRET') ?? '';
  const provided = req.headers.get('x-azib-cron-secret') ?? '';
  if (cronSecret.length < 32 || provided !== cronSecret) {
    return fail('FORBIDDEN', 403);
  }

  let body: unknown = {};
  try {
    const text = await req.text();
    body = text.length === 0 ? {} : JSON.parse(text);
  } catch {
    return fail('INVALID_JSON', 400);
  }
  const parsed = ExpireOffersInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);

  const allowed = assertOfferTransition('active', 'expired', 'system');
  if (!allowed.ok) return fail('INVALID_TRANSITION', 409);

  const { data, error } = await serviceClient().rpc('expire_offers', {
    p_now: parsed.data.now ?? new Date().toISOString(),
  });
  if (error) return fail('SWEEP_FAILED', 500);

  return json({ ok: true, sweep: data }, 200);
});
