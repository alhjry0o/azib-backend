import { z } from 'zod';
export declare const DonationStatusSchema: z.ZodEnum<{
    verified: "verified";
    cancelled: "cancelled";
    pending: "pending";
    declined: "declined";
    confirmed: "confirmed";
    intent_created: "intent_created";
    provider_pending: "provider_pending";
    provider_confirmed: "provider_confirmed";
}>;
export declare const DonationSchema: z.ZodObject<{
    id: z.ZodString;
    donorId: z.ZodString;
    amount: z.ZodNumber;
    currency: z.ZodLiteral<"YER">;
    status: z.ZodEnum<{
        verified: "verified";
        cancelled: "cancelled";
        pending: "pending";
        declined: "declined";
        confirmed: "confirmed";
        intent_created: "intent_created";
        provider_pending: "provider_pending";
        provider_confirmed: "provider_confirmed";
    }>;
    note: z.ZodNullable<z.ZodString>;
    createdAt: z.ZodString;
    updatedAt: z.ZodString;
    dataOrigin: z.ZodEnum<{
        demo: "demo";
        real: "real";
    }>;
    programId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    anonymous: z.ZodOptional<z.ZodBoolean>;
    idempotencyKey: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    providerReference: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    receiptNumber: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    verifiedAt: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    verifiedBy: z.ZodOptional<z.ZodNullable<z.ZodString>>;
}, z.core.$strip>;
export declare const CreateDonationInputSchema: z.ZodObject<{
    donorId: z.ZodString;
    amount: z.ZodNumber;
    note: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    programId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    anonymous: z.ZodOptional<z.ZodBoolean>;
    idempotencyKey: z.ZodOptional<z.ZodNullable<z.ZodString>>;
}, z.core.$strip>;
//# sourceMappingURL=donation.d.ts.map