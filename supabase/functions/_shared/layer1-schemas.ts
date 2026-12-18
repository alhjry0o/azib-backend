import { z } from 'zod';

const Hex64 = z.string().regex(/^[0-9a-f]{64}$/);

export const DocumentInput = z.object({
  kind: z.enum(['identity', 'income_proof', 'engagement_proof', 'other']),
  fileId: z.string().min(1).max(200),
  fileName: z.string().min(1).max(200),
  mimeType: z.string().min(1).max(100),
  sizeBytes: z.number().int().nonnegative(),
  sha256: z.string().min(16).max(128),
});

export const SubmitApplicationInput = z.object({
  programId: z.string().uuid(),
  requestedAmount: z.number().int().positive(),
  notes: z.string().max(1000).nullable().optional(),
  // TRANSIENT: never persisted, never logged. Replaced by server HMACs.
  identityNumber: z.string().min(1).max(64),
  phoneNumber: z.string().min(1).max(32),
  payload: z.unknown(),
  documents: z.array(DocumentInput).max(12),
  consentVersion: z.string().min(1).max(40),
});

export const CreateIntentInput = z.object({
  programId: z.string().uuid().nullable().optional(),
  amount: z.number().int().positive(),
  note: z.string().max(1000).nullable().optional(),
  anonymous: z.boolean().optional(),
  idempotencyKey: z.string().min(1).max(120),
});

export const ConfirmReceiptInput = z.object({
  disbursementId: z.string().uuid(),
  outcome: z.enum(['confirmed', 'disputed']),
  note: z.string().max(1000).nullable().optional(),
});

export const ValidateUploadInput = z.object({
  mimeType: z.string().min(1).max(100),
  sizeBytes: z.number().int().nonnegative(),
  kind: z.enum(['application-doc', 'partner-verification', 'souk-photo', 'cv', 'avatar']),
});

export const ExpireOffersInput = z.object({
  now: z.string().datetime().optional(),
});

export const WebhookInput = z.object({
  provider: z.string().min(1).max(40),
  eventId: z.string().min(1).max(120),
  donationId: z.string().uuid(),
  providerReference: z.string().min(1).max(200),
  outcome: z.enum(['confirmed', 'declined']),
});

export const EmptyInput = z.object({}).strict();

export type SubmitApplicationInput = z.infer<typeof SubmitApplicationInput>;
export type DocumentInput = z.infer<typeof DocumentInput>;
export type CreateIntentInput = z.infer<typeof CreateIntentInput>;
export type ConfirmReceiptInput = z.infer<typeof ConfirmReceiptInput>;
export type ValidateUploadInput = z.infer<typeof ValidateUploadInput>;
export type WebhookInput = z.infer<typeof WebhookInput>;
export type Fingerprint = { readonly kind: 'identity' | 'phone' | 'document'; readonly fingerprint: string };
export type { Hex64 };
