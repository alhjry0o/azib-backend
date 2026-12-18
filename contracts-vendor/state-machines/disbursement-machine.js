// Pure disbursement lifecycle. Maker proposes, a DIFFERENT checker approves,
// finance records proof, the beneficiary confirms or disputes.
// 'confirmed' is beneficiary confirmation; 'paid_recorded' is a recorded payment.
import { AppError } from '../errors.js';
export const DISBURSEMENT_STATUSES = [
    'proposed',
    'approved',
    'paid_recorded',
    'confirmed',
    'disputed',
    'rejected',
];
export const DISBURSEMENT_TRANSITIONS = Object.freeze([
    Object.freeze({ from: 'proposed', to: 'approved', actor: 'checker' }),
    Object.freeze({ from: 'proposed', to: 'rejected', actor: 'checker' }),
    Object.freeze({ from: 'approved', to: 'paid_recorded', actor: 'finance_officer' }),
    Object.freeze({ from: 'paid_recorded', to: 'confirmed', actor: 'beneficiary' }),
    Object.freeze({ from: 'paid_recorded', to: 'disputed', actor: 'beneficiary' }),
    Object.freeze({ from: 'disputed', to: 'paid_recorded', actor: 'finance_officer' }),
]);
const TERMINAL = ['confirmed', 'rejected'];
export function isDisbursementWorkflowStatus(value) {
    return DISBURSEMENT_STATUSES.includes(value);
}
/** Legacy 'pending' → proposed. 'confirmed' now means beneficiary confirmation. */
export function toDisbursementWorkflowStatus(status) {
    if (status === 'pending')
        return 'proposed';
    return isDisbursementWorkflowStatus(status) ? status : 'proposed';
}
export function isDisbursementTerminal(status) {
    return TERMINAL.includes(status);
}
export function canDisbursementTransition(from, to, actor) {
    return DISBURSEMENT_TRANSITIONS.some((t) => t.from === from && t.to === to && (actor === undefined || t.actor === actor));
}
export function nextDisbursementStatuses(from, actor) {
    return DISBURSEMENT_TRANSITIONS.filter((t) => t.from === from && (actor === undefined || t.actor === actor)).map((t) => t.to);
}
export function assertDisbursementTransition(from, to, actor) {
    if (canDisbursementTransition(from, to, actor))
        return { ok: true, value: to };
    return {
        ok: false,
        error: AppError.conflict({
            code: 'INVALID_TRANSITION',
            context: { from, to, actor: actor ?? 'any' },
        }),
    };
}
//# sourceMappingURL=disbursement-machine.js.map