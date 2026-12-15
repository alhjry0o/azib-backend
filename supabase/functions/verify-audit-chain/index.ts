// Thin authorized wrapper. The hash canonicalisation lives in SQL ONLY
// (private.audit_chain_payload), shared by the writer and the verifier, so no
// logic is duplicated in JS. No service key is used: the caller's own RLS
// applies and the SQL function checks audit.integrity.verify itself.
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { lacks, resolveCaller } from '../_shared/authorize.ts';
import { ChainReport } from '../_shared/schemas.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServerEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);

  const client = userClient(token);
  const caller = await resolveCaller(client);
  if (!caller) return fail('FORBIDDEN', 403);
  if (lacks(caller, 'audit.integrity.verify')) return fail('FORBIDDEN', 403);

  const { data, error } = await client.rpc('verify_audit_chain');
  if (error) return fail('CHAIN_VERIFY_FAILED', 403);

  const parsed = ChainReport.safeParse(data);
  if (!parsed.success) return fail('CHAIN_REPORT_SHAPE_INVALID', 502);

  return json({ ok: true, chain: parsed.data });
});
