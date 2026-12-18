// Pure offer lifecycle. 7 statuses, 8 declared transitions.
// 'expired' is written by the system only; the client computes and displays it.
import { AppError } from '../errors.js';
export const OFFER_STATUSES = [
    'draft',
    'in_review',
    'approved',
    'active',
    'expired',
    'rejected',
    'cancelled',
];
export const OFFER_TRANSITIONS = Object.freeze([
    Object.freeze({ from: 'draft', to: 'in_review', actor: 'partner_owner' }),
    Object.freeze({ from: 'in_review', to: 'approved', actor: 'reviewer' }),
    Object.freeze({ from: 'in_review', to: 'rejected', actor: 'reviewer' }),
    Object.freeze({ from: 'approved', to: 'active', actor: 'reviewer' }),
    Object.freeze({ from: 'active', to: 'expired', actor: 'system' }),
    Object.freeze({ from: 'active', to: 'cancelled', actor: 'partner_owner' }),
    Object.freeze({ from: 'expired', to: 'in_review', actor: 'partner_owner' }),
    Object.freeze({ from: 'rejected', to: 'in_review', actor: 'partner_owner' }),
]);
const TERMINAL = ['cancelled'];
export function isOfferWorkflowStatus(value) {
    return OFFER_STATUSES.includes(value);
}
export function toOfferWorkflowStatus(status) {
    return isOfferWorkflowStatus(status) ? status : 'draft';
}
export function isOfferTerminal(status) {
    return TERMINAL.includes(status);
}
export function canOfferTransition(from, to, actor) {
    return OFFER_TRANSITIONS.some((t) => t.from === from && t.to === to && (actor === undefined || t.actor === actor));
}
export function nextOfferStatuses(from, actor) {
    return OFFER_TRANSITIONS.filter((t) => t.from === from && (actor === undefined || t.actor === actor)).map((t) => t.to);
}
export function assertOfferTransition(from, to, actor) {
    if (canOfferTransition(from, to, actor))
        return { ok: true, value: to };
    return {
        ok: false,
        error: AppError.conflict({
            code: 'INVALID_TRANSITION',
            context: { from, to, actor: actor ?? 'any' },
        }),
    };
}
/** The client may never write 'expired' — it is a system-derived state. */
export function isClientWritableOfferStatus(to) {
    return to !== 'expired';
}
//# sourceMappingURL=offer-machine.js.map