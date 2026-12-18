import { z } from 'zod';
export declare const DisbursementStatusSchema: z.ZodEnum<{
    rejected: "rejected";
    approved: "approved";
    pending: "pending";
    proposed: "proposed";
    paid_recorded: "paid_recorded";
    confirmed: "confirmed";
    disputed: "disputed";
}>;
export declare const DisbursementSchema: z.ZodObject<{
    id: z.ZodString;
    applicationId: z.ZodString;
    amount: z.ZodNumber;
    currency: z.ZodLiteral<"YER">;
    status: z.ZodEnum<{
        rejected: "rejected";
        approved: "approved";
        pending: "pending";
        proposed: "proposed";
        paid_recorded: "paid_recorded";
        confirmed: "confirmed";
        disputed: "disputed";
    }>;
    providerReference: z.ZodNullable<z.ZodString>;
    createdAt: z.ZodString;
    updatedAt: z.ZodString;
    dataOrigin: z.ZodEnum<{
        demo: "demo";
        real: "real";
    }>;
    makerId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    checkerId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    approvedAt: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    paidAt: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    beneficiaryConfirmedAt: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    rejectionReasonKey: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    disputeNote: z.ZodOptional<z.ZodNullable<z.ZodString>>;
}, z.core.$strip>;
export declare const CreateDisbursementInputSchema: z.ZodObject<{
    applicationId: z.ZodString;
    amount: z.ZodNumber;
    makerId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
}, z.core.$strip>;
//# sourceMappingURL=disbursement.d.ts.map