// Pure financial guards. No IO, no React, no repository imports.
import { AppError } from '../errors.js';
import { ok } from '../result.js';
/** Maker and Checker must be different people; a missing maker cannot be separated. */
export function assertDistinctMakerChecker(makerId, checkerId) {
    if (!makerId || makerId.trim().length === 0) {
        return { ok: false, error: AppError.conflict({ code: 'MAKER_REQUIRED' }) };
    }
    if (!checkerId || checkerId.trim().length === 0) {
        return { ok: false, error: AppError.validation({ code: 'CHECKER_REQUIRED' }) };
    }
    if (makerId === checkerId) {
        return { ok: false, error: AppError.forbidden({ code: 'MAKER_EQUALS_CHECKER' }) };
    }
    return ok(undefined);
}
export function assertProofReference(reference) {
    const trimmed = (reference ?? '').trim();
    if (trimmed.length === 0) {
        return { ok: false, error: AppError.validation({ code: 'PROOF_REQUIRED' }) };
    }
    if (trimmed.length > 200) {
        return { ok: false, error: AppError.validation({ code: 'PROOF_TOO_LONG' }) };
    }
    return ok(trimmed);
}
export function assertPositiveIntegerAmount(amount) {
    if (!Number.isInteger(amount) || amount <= 0) {
        return { ok: false, error: AppError.validation({ code: 'INVALID_AMOUNT' }) };
    }
    return ok(amount);
}
/** Cumulative disbursements may never exceed the approved requested amount. */
export function assertAmountWithinCap(existingTotal, amount, cap) {
    const valid = assertPositiveIntegerAmount(amount);
    if (!valid.ok)
        return valid;
    if (!Number.isFinite(existingTotal) || existingTotal < 0) {
        return { ok: false, error: AppError.validation({ code: 'INVALID_EXISTING_TOTAL' }) };
    }
    if (existingTotal + amount > cap) {
        return { ok: false, error: AppError.conflict({ code: 'AMOUNT_CAP_EXCEEDED' }) };
    }
    return ok(undefined);
}
/** HRD invariant: a live disbursement requires approved, closed or suspended. */
export const DISBURSABLE_APPLICATION_STATUSES = [
    'approved',
    'closed',
    'suspended',
];
export function assertApplicationDisbursable(status) {
    if (!DISBURSABLE_APPLICATION_STATUSES.includes(status)) {
        return { ok: false, error: AppError.conflict({ code: 'APPLICATION_NOT_APPROVED' }) };
    }
    return ok(undefined);
}
/** Rejected proposals do not consume the cap. */
export function committedTotal(rows) {
    let sum = 0;
    for (const row of rows) {
        if (row.status === 'rejected')
            continue;
        if (Number.isFinite(row.amount))
            sum += row.amount;
    }
    return sum;
}
//# sourceMappingURL=guards.js.map