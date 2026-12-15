// Separation-of-duties rules as DATA. There is no bypass row: not for a
// privileged role, not for an elevated (JIT) session, not for super_admin.
export const SOD_ACTIONS = [
    'disbursement.approve',
    'review.cast_vote',
    'export.approve',
    'role.grant',
];
export const SOD_RULES = Object.freeze([
    Object.freeze({
        id: 'maker-not-checker',
        kind: 'distinct-actors',
        actions: Object.freeze(['disbursement.approve', 'export.approve']),
        code: 'MAKER_EQUALS_CHECKER',
        allowOverride: false,
    }),
    Object.freeze({
        id: 'auditor-exclusive',
        kind: 'exclusive-role',
        actions: 'any',
        code: 'AUDITOR_ROLE_CONFLICT',
        allowOverride: false,
    }),
    Object.freeze({
        id: 'two-person-privileged-grant',
        kind: 'two-person',
        actions: Object.freeze(['role.grant']),
        code: 'TWO_PERSON_REQUIRED',
        allowOverride: false,
    }),
    Object.freeze({
        id: 'coi-self',
        kind: 'conflict-self',
        actions: 'any',
        code: 'COI_SELF',
        allowOverride: false,
    }),
    Object.freeze({
        id: 'coi-related',
        kind: 'conflict-related',
        actions: 'any',
        code: 'COI_RELATED',
        allowOverride: false,
    }),
]);
export function isSodAction(value) {
    return SOD_ACTIONS.includes(value);
}
export function rulesForAction(action) {
    return Object.freeze(SOD_RULES.filter((rule) => rule.actions === 'any' || rule.actions.includes(action)));
}
//# sourceMappingURL=rules.js.map