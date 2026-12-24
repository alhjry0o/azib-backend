// TWO LAYERS — see P19.1 §0.
//
// (A) mode 'pre'  : ADVISORY ONLY. It compares CLIENT-DECLARED mime/size against
//                   the versioned contracts limits. A crafted client can lie.
//                   The response says so explicitly (securityControl:false).
// (B) mode 'post' : ENFORCEMENT. The SERVICE client downloads the stored object
//                   from Storage, sniffs the REAL magic bytes, compares them with
//                   the declared MIME, enforces the real size, and DELETES the
//                   object on any mismatch. Bytes come from the server, not the
//                   caller — this is the actual control.
//
// No bytes and no object path are ever logged.
import { hasServiceEnv, serviceClient, userClient } from '../_shared/clients.ts';
import { resolveAppUser } from '../_shared/app-user.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';
import { RULES_V1 } from '../_shared/layer1-contracts.ts';
import {
  consumeRateLimit,
  ratePostLimit,
  ratePreLimit,
  rateWindowSeconds,
} from '../_shared/rate-limit.ts';
import { z } from 'zod';

const BUCKETS = [
  'application-docs',
  'partner-verification',
  'souk-photos',
  'cv',
  'avatars-public-optional',
] as const;
type Bucket = (typeof BUCKETS)[number];

type UploadKind = 'application-doc' | 'partner-verification' | 'souk-photo' | 'cv' | 'avatar';
const KIND_BUCKET: Readonly<Record<UploadKind, Bucket>> = Object.freeze({
  'application-doc': 'application-docs',
  'partner-verification': 'partner-verification',
  'souk-photo': 'souk-photos',
  cv: 'cv',
  avatar: 'avatars-public-optional',
});

const IMAGE_TYPES: readonly string[] = ['image/jpeg', 'image/png'];

/** Real file signatures. Declared here because contracts carry MIME, not bytes. */
const SIGNATURES: readonly { readonly mime: string; readonly bytes: readonly number[] }[] =
  Object.freeze([
    Object.freeze({ mime: 'image/jpeg', bytes: Object.freeze([0xff, 0xd8, 0xff]) }),
    Object.freeze({
      mime: 'image/png',
      bytes: Object.freeze([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    }),
    Object.freeze({ mime: 'application/pdf', bytes: Object.freeze([0x25, 0x50, 0x44, 0x66]) }),
  ]);

export function sniffMime(head: Uint8Array): string | null {
  for (const sig of SIGNATURES) {
    if (head.length < sig.bytes.length) continue;
    let match = true;
    for (let i = 0; i < sig.bytes.length; i += 1) {
      if (head[i] !== sig.bytes[i]) {
        match = false;
        break;
      }
    }
    if (match) return sig.mime;
  }
  return null;
}

const PreInput = z.object({
  mode: z.literal('pre').optional(),
  kind: z.enum(['application-doc', 'partner-verification', 'souk-photo', 'cv', 'avatar']),
  mimeType: z.string().min(1).max(100),
  sizeBytes: z.number().int().nonnegative(),
});

const PostInput = z.object({
  mode: z.literal('post'),
  kind: z.enum(['application-doc', 'partner-verification', 'souk-photo', 'cv', 'avatar']),
  objectPath: z.string().min(1).max(400),
  declaredMimeType: z.string().min(1).max(100),
});

function limitsFor(kind: string, mime: string): { maxBytes: number; allowed: readonly string[] } {
  const limits = RULES_V1.documentLimits;
  const imageOnly = kind === 'souk-photo' || kind === 'avatar';
  const allowed = imageOnly ? IMAGE_TYPES : limits.allowedMimeTypes;
  const maxBytes = mime === 'application/pdf'
    ? limits.pdfMaxBytes
    : (imageOnly ? Math.min(limits.imageMaxBytes, 5242880) : limits.imageMaxBytes);
  return { maxBytes, allowed };
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServiceEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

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

  const isPost = (body as { mode?: unknown } | null)?.mode === 'post';
  const admin = serviceClient();
  const decision = await consumeRateLimit(
    admin,
    `validate-upload:${isPost ? 'post' : 'pre'}:${user.userId}`,
    isPost ? ratePostLimit() : ratePreLimit(),
    rateWindowSeconds(),
  );
  // Fail-closed: a broken limiter must not disable the control.
  if (decision === null) return fail('RATE_LIMIT_UNAVAILABLE', 503);
  if (!decision.allowed) return fail('RATE_LIMITED', 429);

  if (!isPost) {
    const parsed = PreInput.safeParse(body);
    if (!parsed.success) return fail('VALIDATION_FAILED', 400);
    const input = parsed.data;
    const { maxBytes, allowed } = limitsFor(input.kind, input.mimeType);
    if (!allowed.includes(input.mimeType)) return fail('MIME_NOT_ALLOWED', 415);
    if (input.sizeBytes > maxBytes) return fail('FILE_TOO_LARGE', 413);
    return json({
      ok: true,
      // DECLARED: this is advice, not a security control.
      advisory: true,
      securityControl: false,
      bucket: KIND_BUCKET[input.kind],
      pathPrefix: user.userId,
      maxBytes,
      allowedMimeTypes: allowed,
      nextStep: 'upload then call mode:post for byte enforcement',
    }, 200);
  }

  const parsed = PostInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;
  const bucket = KIND_BUCKET[input.kind];

  // Ownership: the object path MUST start with the caller's uid (0041 policy).
  const prefix = `${user.userId}/`;
  if (!input.objectPath.startsWith(prefix) || input.objectPath.includes('..')) {
    return fail('OBJECT_PATH_FORBIDDEN', 403);
  }
  // Storage object names INCLUDE the owner prefix. The prefix check above is
  // AUTHORIZATION only; stripping it here made every download miss the object
  // and every removal target a non-existent name.
  const objectName = input.objectPath;
  if (objectName.slice(prefix.length).length === 0) return fail('OBJECT_PATH_FORBIDDEN', 403);
  const { data: blob, error: downloadError } = await admin.storage.from(bucket).download(objectName);
  if (downloadError || !blob) return fail('OBJECT_NOT_FOUND', 404);

  const buffer = await blob.arrayBuffer();
  const head = new Uint8Array(buffer.slice(0, 16));
  const detected = sniffMime(head);
  const { maxBytes, allowed } = limitsFor(input.kind, input.declaredMimeType);

  const remove = async (): Promise<void> => {
    await admin.storage.from(bucket).remove([objectName]);
  };

  if (detected === null || detected !== input.declaredMimeType || !allowed.includes(detected)) {
    await remove();
    return fail('MIME_BYTES_MISMATCH', 415);
  }
  if (blob.size > maxBytes || blob.size === 0) {
    await remove();
    return fail('FILE_TOO_LARGE', 413);
  }

  return json({
    ok: true,
    advisory: false,
    securityControl: true,
    bucket,
    verifiedMime: detected,
    verifiedSizeBytes: blob.size,
    maxBytes,
  }, 200);
});
