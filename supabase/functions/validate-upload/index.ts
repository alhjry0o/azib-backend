// Pre-upload validation. Limits come from the versioned contracts rules, never
// from a number written here. No file is uploaded and no row is written by
// this function: document registration happens inside submit-application.
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';
import { ValidateUploadInput } from '../_shared/layer1-schemas.ts';
import { RULES_V1 } from '../_shared/layer1-contracts.ts';

const IMAGE_TYPES: readonly string[] = ['image/jpeg', 'image/png'];

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServerEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);
  const user = await resolveAppUser(userClient(token));
  if (!user) return fail('NO_SESSION', 401);

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return fail('INVALID_JSON', 400);
  }
  const parsed = ValidateUploadInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;

  const limits = RULES_V1.documentLimits;
  const imageOnly = input.kind === 'souk-photo' || input.kind === 'avatar';
  const allowedTypes = imageOnly ? IMAGE_TYPES : limits.allowedMimeTypes;
  const maxBytes = input.mimeType === 'application/pdf'
    ? limits.pdfMaxBytes
    : (imageOnly ? Math.min(limits.imageMaxBytes, 5242880) : limits.imageMaxBytes);

  const bucket = {
    'application-doc': 'application-docs',
    'partner-verification': 'partner-verification',
    'souk-photo': 'souk-photos',
    cv: 'cv',
    avatar: 'avatars-public-optional',
  }[input.kind];

  if (!allowedTypes.includes(input.mimeType)) {
    return fail('MIME_NOT_ALLOWED', 415);
  }
  if (input.sizeBytes > maxBytes) return fail('FILE_TOO_LARGE', 413);

  return json({
    ok: true,
    bucket,
    // The object path MUST start with the owner's uid (storage policy 0041).
    pathPrefix: user.userId,
    maxBytes,
    allowedMimeTypes: allowedTypes,
  }, 200);
});
