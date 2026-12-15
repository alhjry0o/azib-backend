import { z } from 'zod';
/** Publishing a policy is a sensitive permission; the schema carries no value defaults. */
export declare const AdminSettingsPolicySchema: z.ZodObject<{
    key: z.ZodString;
    value: z.ZodRecord<z.ZodString, z.ZodUnknown>;
    version: z.ZodNumber;
    publishedBy: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    publishedAt: z.ZodOptional<z.ZodNullable<z.ZodString>>;
}, z.core.$strip>;
export declare const PublishAdminSettingsPolicyInputSchema: z.ZodObject<{
    key: z.ZodString;
    value: z.ZodRecord<z.ZodString, z.ZodUnknown>;
    publishedBy: z.ZodString;
}, z.core.$strip>;
//# sourceMappingURL=settings-policy.d.ts.map