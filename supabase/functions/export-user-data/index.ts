// Own rows only. The SQL RPC is the boundary: no counterparty profile, no
// other user's phone, no reviewer note, and no advisory score.
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServerEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);
  const client = userClient(token);
  const user = await resolveAppUser(client);
  if (!user) return fail('NO_SESSION', 401);

  const { data, error } = await client.rpc('export_my_data');
  if (error) return fail('EXPORT_FAILED', 500);

  return json({ ok: true, export: data }, 200);
});
