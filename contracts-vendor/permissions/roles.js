// Default role catalog. Composition only — every id comes from catalog.ts, so
// no permission string is duplicated here. This is a DEFAULT, not an approved
// policy; the server is the authority (Server-Authoritative).
import { MODULE_KEYS, SENSITIVE_PERMISSIONS, isSensitivePermission, moduleBasePermissions, moduleReadPermissions, } from './catalog.js';
export const ADMIN_ROLES = [
    'super_admin',
    'platform_admin',
    'operations_manager',
    'assistance_reviewer',
    'financial_reviewer',
    'finance_officer',
    'partner_manager',
    'wedding_manager',
    'content_manager',
    'volunteer_manager',
    'customer_support',
    'auditor',
];
export function isAdminRole(value) {
    return ADMIN_ROLES.includes(value);
}
function baseOf(...modules) {
    return Object.freeze(modules.flatMap((module) => [...moduleBasePermissions(module)]));
}
function readOf(...modules) {
    return Object.freeze(modules.flatMap((module) => [...moduleReadPermissions(module)]));
}
const ALL_BASE = baseOf(...MODULE_KEYS);
/**
 * super_admin holds governance, NOT operational decision/approval: casting a
 * vote or approving a disbursement stays with the reviewer/finance roles so
 * separation of duties cannot be collapsed by a single account.
 */
export const ROLE_GRANTS = Object.freeze({
    super_admin: Object.freeze([
        ...ALL_BASE,
        'rbac.role.assign',
        'settings.policy.publish',
        'audit.integrity.verify',
    ]),
    platform_admin: Object.freeze([
        ...baseOf('auth', 'rbac', 'dashboard', 'settings', 'users', 'notifications', 'audit'),
        'rbac.role.assign',
        'settings.policy.publish',
    ]),
    operations_manager: Object.freeze([
        ...baseOf('dashboard', 'assist', 'reviews', 'fin', 'weddings', 'partners', 'souk', 'jobs', 'volunteers', 'report', 'notifications', 'users'),
        'report.export.sensitive.request',
        'report.export.sensitive.approve',
    ]),
    assistance_reviewer: Object.freeze([
        ...baseOf('assist', 'reviews', 'dashboard'),
        'assist.docs.view_sensitive',
        'assist.pii.reveal',
        'assist.decision.cast_vote',
    ]),
    financial_reviewer: Object.freeze([
        ...baseOf('fin', 'dashboard', 'report'),
        'fin.disbursement.approve',
    ]),
    finance_officer: Object.freeze([
        ...baseOf('fin', 'dashboard'),
        'fin.disbursement.create',
    ]),
    partner_manager: Object.freeze([...baseOf('partners', 'dashboard', 'report')]),
    wedding_manager: Object.freeze([...baseOf('weddings', 'dashboard', 'report')]),
    content_manager: Object.freeze([...baseOf('cms', 'dashboard')]),
    volunteer_manager: Object.freeze([...baseOf('volunteers', 'jobs', 'dashboard')]),
    customer_support: Object.freeze([...baseOf('users', 'dashboard')]),
    auditor: Object.freeze([
        ...readOf(...MODULE_KEYS),
        'audit.integrity.verify',
    ]),
});
/** Roles holding at least one sensitive permission — the two-person rule set. */
export const PRIVILEGED_ROLES = Object.freeze(ADMIN_ROLES.filter((role) => ROLE_GRANTS[role].some((id) => isSensitivePermission(id))));
export function isPrivilegedRole(value) {
    return PRIVILEGED_ROLES.includes(value);
}
/** Unknown roles contribute nothing (deny by default). Output is deduped+sorted. */
export function permissionsForRoles(roles) {
    const set = new Set();
    for (const role of roles) {
        if (!isAdminRole(role))
            continue;
        for (const id of ROLE_GRANTS[role])
            set.add(id);
    }
    return Object.freeze([...set].sort());
}
export function hasPermission(permissions, id) {
    return permissions.includes(id);
}
export function sensitiveGrantsOf(role) {
    return Object.freeze(ROLE_GRANTS[role].filter((id) => isSensitivePermission(id)));
}
export const SENSITIVE_COUNT = SENSITIVE_PERMISSIONS.length;
//# sourceMappingURL=roles.js.map