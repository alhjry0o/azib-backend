import { z } from 'zod';
import { IdSchema, IsoDateSchema } from '../common.js';
/** Publishing a policy is a sensitive permission; the schema carries no value defaults. */
export const AdminSettingsPolicySchema = z.object({
    key: IdSchema,
    value: z.record(z.string(), z.unknown()),
    version: z.number().int().positive(),
    publishedBy: IdSchema.nullable().optional(),
    publishedAt: IsoDateSchema.nullable().optional(),
});
export const PublishAdminSettingsPolicyInputSchema = z.object({
    key: IdSchema,
    value: z.record(z.string(), z.unknown()),
    publishedBy: IdSchema,
});
//# sourceMappingURL=settings-policy.js.map