export const EMPTY_DEDUP_SIGNALS = Object.freeze({
    identityDuplicate: false,
    phoneDuplicate: false,
    documentReused: false,
    recentSubmissionCount: 0,
});
export function obligationsTotal(payload) {
    const o = payload.obligations;
    return o.monthlyRent + o.monthlyDebtPayments + o.monthlyEssentials;
}
export function detectFlags(input, rules) {
    const flags = [];
    const push = (key) => {
        flags.push(Object.freeze({ key, labelKey: `assistance:flags.${key}` }));
    };
    if (input.signals.identityDuplicate)
        push('identityDuplicate');
    if (input.signals.phoneDuplicate)
        push('phoneDuplicate');
    if (input.signals.documentReused)
        push('documentReused');
    if (input.signals.recentSubmissionCount >= rules.thresholds.rapidResubmissionMax) {
        push('rapidResubmission');
    }
    const income = input.payload.income.monthlyIncome;
    const obligations = obligationsTotal(input.payload);
    if (income > 0 &&
        obligations > income * rules.thresholds.obligationsIncomeMismatchRatio) {
        push('incomeObligationMismatch');
    }
    return Object.freeze(flags);
}
//# sourceMappingURL=flags.js.map