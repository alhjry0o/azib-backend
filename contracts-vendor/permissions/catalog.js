// Permission catalog: DATA + pure derivation. `module.resource.action`.
// parse rule: module = first segment, action = last segment, resource = middle.
// Sensitive permissions are IN the catalog but never bundled into a module's
// base grant — they must be given explicitly. No mutable state, no IO.
export const MODULE_KEYS = [
    'auth',
    'rbac',
    'dashboard',
    'assist',
    'reviews',
    'fin',
    'weddings',
    'partners',
    'souk',
    'jobs',
    'volunteers',
    'cms',
    'users',
    'report',
    'notifications',
    'audit',
    'settings',
];
/** Independent sensitive permissions. Granted explicitly, never bundled. */
export const SENSITIVE_PERMISSIONS = [
    'assist.docs.view_sensitive',
    'assist.pii.reveal',
    'assist.decision.cast_vote',
    'fin.disbursement.create',
    'fin.disbursement.approve',
    'report.export.sensitive.request',
    'report.export.sensitive.approve',
    'rbac.role.assign',
    'settings.policy.publish',
    'audit.integrity.verify',
];
const READ_ACTIONS = Object.freeze(['read', 'list']);
const SPEC = Object.freeze([
    { module: 'auth', resources: [
            { resource: 'session', actions: ['read', 'create', 'revoke'] },
            { resource: 'account', actions: ['read', 'list', 'update', 'archive'] },
        ] },
    { module: 'rbac', resources: [
            { resource: 'role', actions: ['read', 'list', 'assign'] },
            { resource: 'grant', actions: ['read', 'list', 'create', 'revoke'] },
        ] },
    { module: 'dashboard', resources: [
            { resource: 'overview', actions: ['read'] },
            { resource: 'queue', actions: ['read', 'list'] },
        ] },
    { module: 'assist', resources: [
            { resource: 'application', actions: [
                    'read', 'list', 'create', 'update', 'submit', 'withdraw', 'review',
                    'request_info', 'assign', 'suspend', 'close', 'reopen',
                ] },
            { resource: 'decision', actions: ['read', 'cast_vote'] },
            { resource: 'docs', actions: ['read', 'view_sensitive'] },
            { resource: 'pii', actions: ['reveal'] },
        ] },
    { module: 'reviews', resources: [
            { resource: 'review', actions: ['read', 'list', 'create', 'update'] },
            { resource: 'committee', actions: ['read', 'list', 'create', 'update', 'archive'] },
            { resource: 'vote', actions: ['read', 'cast'] },
        ] },
    { module: 'fin', resources: [
            { resource: 'program', actions: ['read', 'list', 'create', 'update', 'archive'] },
            { resource: 'allocation', actions: ['read', 'list', 'create', 'update', 'archive'] },
            { resource: 'disbursement', actions: ['read', 'list', 'create', 'approve'] },
            { resource: 'receipt', actions: ['read', 'list'] },
        ] },
    { module: 'weddings', resources: [
            { resource: 'group', actions: ['read', 'list', 'create', 'update', 'archive'] },
            { resource: 'budget', actions: ['read', 'list', 'update'] },
            { resource: 'member', actions: ['read', 'list', 'update'] },
        ] },
    { module: 'partners', resources: [
            { resource: 'partner', actions: ['read', 'list', 'create', 'update', 'archive'] },
            { resource: 'verification', actions: ['read', 'list', 'create', 'update'] },
            { resource: 'offer', actions: ['read', 'list', 'update', 'archive'] },
        ] },
    { module: 'souk', resources: [
            { resource: 'item', actions: ['read', 'list', 'update', 'archive'] },
            { resource: 'request', actions: ['read', 'list', 'update'] },
            { resource: 'report', actions: ['read', 'list', 'update'] },
        ] },
    { module: 'jobs', resources: [
            { resource: 'job', actions: ['read', 'list', 'update', 'archive'] },
            { resource: 'application', actions: ['read', 'list', 'update'] },
            { resource: 'report', actions: ['read', 'list', 'update'] },
        ] },
    { module: 'volunteers', resources: [
            { resource: 'profile', actions: ['read', 'list', 'update'] },
            { resource: 'task', actions: ['read', 'list', 'create', 'update', 'archive'] },
        ] },
    { module: 'cms', resources: [
            { resource: 'article', actions: ['read', 'list', 'create', 'update', 'archive'] },
            { resource: 'charter', actions: ['read', 'list', 'update'] },
        ] },
    { module: 'users', resources: [
            { resource: 'profile', actions: ['read', 'list', 'update'] },
            { resource: 'ticket', actions: ['read', 'list', 'create', 'update', 'archive'] },
        ] },
    { module: 'report', resources: [
            { resource: 'summary', actions: ['read', 'list'] },
            { resource: 'export', actions: ['read', 'list'] },
            { resource: 'export.sensitive', actions: ['request', 'approve'] },
        ] },
    { module: 'notifications', resources: [
            { resource: 'notification', actions: ['read', 'list', 'create'] },
            { resource: 'task', actions: ['read', 'list', 'create', 'update'] },
        ] },
    { module: 'audit', resources: [
            { resource: 'entry', actions: ['read', 'list', 'append'] },
            { resource: 'integrity', actions: ['verify'] },
        ] },
    { module: 'settings', resources: [
            { resource: 'config', actions: ['read', 'list', 'update'] },
            { resource: 'policy', actions: ['read', 'list', 'publish'] },
        ] },
]);
function buildIds(filter, module) {
    const out = [];
    for (const spec of SPEC) {
        if (module !== undefined && spec.module !== module)
            continue;
        for (const resource of spec.resources) {
            for (const action of resource.actions) {
                const id = `${spec.module}.${resource.resource}.${action}`;
                const sensitive = SENSITIVE_PERMISSIONS.includes(id);
                // Privileged reopening is an explicit grant, never part of a module base grant.
                const explicitOnly = sensitive || id === 'assist.application.reopen';
                if (filter === 'base' && explicitOnly)
                    continue;
                if (filter === 'read' && !READ_ACTIONS.includes(action))
                    continue;
                out.push(id);
            }
        }
    }
    return Object.freeze(out);
}
/** Every permission id in the catalog, including the sensitive ones. */
export const PERMISSIONS = buildIds('all');
export function isModuleKey(value) {
    return MODULE_KEYS.includes(value);
}
export function isPermission(value) {
    return PERMISSIONS.includes(value);
}
export function isSensitivePermission(value) {
    return SENSITIVE_PERMISSIONS.includes(value);
}
/**
 * Derived once from SPEC, where `module` is already a ModuleKey and every
 * resource/action is a non-empty literal. No indexed access and no redundant
 * defensive guard — so there is no unreachable branch to cover.
 * Behaviour is identical for every possible input.
 */
function buildParsed() {
    const map = new Map();
    for (const spec of SPEC) {
        for (const resource of spec.resources) {
            for (const action of resource.actions) {
                map.set(`${spec.module}.${resource.resource}.${action}`, Object.freeze({ module: spec.module, resource: resource.resource, action }));
            }
        }
    }
    return map;
}
const PARSED_PERMISSIONS = buildParsed();
/** Returns null for anything not in the catalog — never a guess. */
export function parsePermission(value) {
    return PARSED_PERMISSIONS.get(value) ?? null;
}
export function modulePermissions(module) {
    return buildIds('all', module);
}
/** Module grants WITHOUT any sensitive permission. */
export function moduleBasePermissions(module) {
    return buildIds('base', module);
}
/** Read/list only — used for read-only roles such as Auditor. */
export function moduleReadPermissions(module) {
    return buildIds('read', module);
}
//# sourceMappingURL=catalog.js.map