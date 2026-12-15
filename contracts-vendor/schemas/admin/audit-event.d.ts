import { z } from 'zod';
/**
 * Append-only. There is deliberately NO update schema and NO delete schema:
 * the audit trail cannot be edited from any client (HRD rule #9).
 */
export declare const AdminAuditEventSchema: z.ZodObject<{
    id: z.ZodString;
    actorId: z.ZodString;
    action: z.ZodString;
    target: z.ZodString;
    meta: z.ZodRecord<z.ZodString, z.ZodUnknown>;
    createdAt: z.ZodString;
    dataOrigin: z.ZodEnum<{
        demo: "demo";
        real: "real";
    }>;
}, z.core.$strip>;
export declare const AppendAdminAuditEventInputSchema: z.ZodObject<{
    actorId: z.ZodString;
    action: z.ZodString;
    target: z.ZodString;
    meta: z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodUnknown>>;
}, z.core.$strip>;
//# sourceMappingURL=audit-event.d.ts.map