// Unified application axis (M2 / ADR-0124). PURE: no imports at all, so this
// module is already inside the future contracts boundary.
// Actor-free by design: the HRD table is a plain state table. Privileged
// reopenings are declared separately instead of inventing an actor model.
export const APPLICATION_STATUSES = [
    'draft',
    'submitted',
    'under_review',
    'info_required',
    'committee_review',
    'approved',
    'rejected',
    'waitlisted',
    'suspended',
    'withdrawn',
    'closed',
];
export const APPLICATION_TRANSITIONS = Object.freeze([
    Object.freeze({ from: 'draft', to: 'submitted' }),
    Object.freeze({ from: 'draft', to: 'withdrawn' }),
    Object.freeze({ from: 'submitted', to: 'under_review' }),
    Object.freeze({ from: 'submitted', to: 'withdrawn' }),
    Object.freeze({ from: 'under_review', to: 'info_required' }),
    Object.freeze({ from: 'under_review', to: 'committee_review' }),
    Object.freeze({ from: 'under_review', to: 'waitlisted' }),
    Object.freeze({ from: 'under_review', to: 'rejected' }),
    Object.freeze({ from: 'under_review', to: 'suspended' }),
    Object.freeze({ from: 'under_review', to: 'withdrawn' }),
    Object.freeze({ from: 'info_required', to: 'under_review' }),
    Object.freeze({ from: 'info_required', to: 'withdrawn' }),
    Object.freeze({ from: 'committee_review', to: 'approved' }),
    Object.freeze({ from: 'committee_review', to: 'rejected' }),
    Object.freeze({ from: 'committee_review', to: 'waitlisted' }),
    Object.freeze({ from: 'committee_review', to: 'info_required' }),
    Object.freeze({ from: 'committee_review', to: 'suspended' }),
    Object.freeze({ from: 'committee_review', to: 'withdrawn' }),
    Object.freeze({ from: 'waitlisted', to: 'committee_review' }),
    Object.freeze({ from: 'waitlisted', to: 'approved' }),
    Object.freeze({ from: 'waitlisted', to: 'closed' }),
    Object.freeze({ from: 'waitlisted', to: 'withdrawn' }),
    Object.freeze({ from: 'approved', to: 'suspended' }),
    Object.freeze({ from: 'approved', to: 'withdrawn' }),
    Object.freeze({ from: 'approved', to: 'closed' }),
    Object.freeze({ from: 'rejected', to: 'under_review' }),
    Object.freeze({ from: 'rejected', to: 'closed' }),
    Object.freeze({ from: 'suspended', to: 'under_review' }),
    Object.freeze({ from: 'suspended', to: 'closed' }),
    Object.freeze({ from: 'suspended', to: 'withdrawn' }),
    Object.freeze({ from: 'withdrawn', to: 'closed' }),
]);
/** Reopening a decided request requires an explicit privilege. */
export const PRIVILEGED_APPLICATION_TRANSITIONS = Object.freeze([
    Object.freeze({ from: 'rejected', to: 'under_review' }),
    Object.freeze({ from: 'suspended', to: 'under_review' }),
]);
export const TERMINAL_APPLICATION_STATUSES = Object.freeze([
    'closed',
]);
export function isApplicationStatus(value) {
    return APPLICATION_STATUSES.includes(value);
}
export function isApplicationTerminal(status) {
    return TERMINAL_APPLICATION_STATUSES.includes(status);
}
export function canApplicationTransition(from, to) {
    return APPLICATION_TRANSITIONS.some((t) => t.from === from && t.to === to);
}
export function nextApplicationStatuses(from) {
    return APPLICATION_TRANSITIONS.filter((t) => t.from === from).map((t) => t.to);
}
export function requiresPrivilege(from, to) {
    return PRIVILEGED_APPLICATION_TRANSITIONS.some((t) => t.from === from && t.to === to);
}
//# sourceMappingURL=application-status.js.map