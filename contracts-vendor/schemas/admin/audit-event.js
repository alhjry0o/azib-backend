import { z } from 'zod';
import { DataOriginSchema, IdSchema, IsoDateSchema } from '../common.js';
/**
 * Append-only. There is deliberately NO update schema and NO delete schema:
 * the audit trail cannot be edited from any client (HRD rule #9).
 */
export const AdminAuditEventSchema = z.object({
    id: IdSchema,
    actorId: IdSchema,
    action: z.string().min(1).max(200),
    target: z.string().min(1).max(200),
    meta: z.record(z.string(), z.unknown()),
    createdAt: IsoDateSchema,
    dataOrigin: DataOriginSchema,
});
export const AppendAdminAuditEventInputSchema = z.object({
    actorId: IdSchema,
    action: z.string().min(1).max(200),
    target: z.string().min(1).max(200),
    meta: z.record(z.string(), z.unknown()).optional(),
});
//# sourceMappingURL=audit-event.js.map