// JSON responses only. No secret, no token and no raw payload is ever logged.
export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });
}

export function fail(code: string, status: number, detail?: string): Response {
  return json({ ok: false, error: { code, detail: detail ?? null } }, status);
}

export function methodNotAllowed(): Response {
  return fail('METHOD_NOT_ALLOWED', 405);
}

/** Reads a bearer token WITHOUT ever logging it. */
export function bearer(req: Request): string | null {
  const header = req.headers.get('authorization') ?? '';
  const match = /^Bearer\s+(.+)$/i.exec(header.trim());
  return match?.[1] ?? null;
}
