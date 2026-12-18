// Archive + de-identify + revoke. NEVER a hard delete of important records and
// NEVER an invented retention window: the purge decision stays open.
// Auth-side session revocation is a DECLARED OPEN ITEM (Admin API unverified).
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';
import { EmptyInput } from '../_shared/layer1-schemas.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServerEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);
  const client = userClient(token);
  const user = await resolveAppUser(client);
  if (!user) return fail('NO_SESSION', 401);

  let body: unknown = {};
  try {
    const text = await req.text();
    body = text.length === 0 ? {} : JSON.parse(text);
  } catch {
    return fail('INVALID_JSON', 400);
  }
  if (!EmptyInput.safeParse(body).success) return fail('VALIDATION_FAILED', 400);

  const { data, error } = await client.rpc('request_account_deletion');
  if (error) return fail('DELETION_FAILED', 500);

  // The caller's own session is dropped locally; server-side session
  // revocation is NOT claimed here.
  await client.auth.signOut();

  return json({
    ok: true,
    deletion: data,
    openItem: 'AUTH_SESSION_REVOCATION_NOT_IMPLEMENTED',
  }, 200);
});
