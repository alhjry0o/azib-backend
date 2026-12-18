export type DisbursementStatus = 'pending' | 'proposed' | 'approved' | 'paid_recorded' | 'confirmed' | 'disputed' | 'rejected';
export type DisbursementActor = 'maker' | 'checker' | 'finance_officer' | 'beneficiary' | 'system';
export type DisbursementEvent = {
    readonly type: 'approve';
    readonly checkerId: string;
} | {
    readonly type: 'reject';
    readonly checkerId: string;
    readonly reasonKey: string;
} | {
    readonly type: 'record_payment';
    readonly providerReference: string;
} | {
    readonly type: 're_record_payment';
    readonly providerReference: string;
} | {
    readonly type: 'beneficiary_confirm';
} | {
    readonly type: 'beneficiary_dispute';
    readonly note: string;
};
//# sourceMappingURL=disbursement.d.ts.map