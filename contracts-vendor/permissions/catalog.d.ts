export declare const MODULE_KEYS: readonly ["auth", "rbac", "dashboard", "assist", "reviews", "fin", "weddings", "partners", "souk", "jobs", "volunteers", "cms", "users", "report", "notifications", "audit", "settings"];
export type ModuleKey = (typeof MODULE_KEYS)[number];
/** Independent sensitive permissions. Granted explicitly, never bundled. */
export declare const SENSITIVE_PERMISSIONS: readonly ["assist.docs.view_sensitive", "assist.pii.reveal", "assist.decision.cast_vote", "fin.disbursement.create", "fin.disbursement.approve", "report.export.sensitive.request", "report.export.sensitive.approve", "rbac.role.assign", "settings.policy.publish", "audit.integrity.verify"];
export type SensitivePermission = (typeof SENSITIVE_PERMISSIONS)[number];
/** Every permission id in the catalog, including the sensitive ones. */
export declare const PERMISSIONS: readonly string[];
export type PermissionId = string;
export declare function isModuleKey(value: string): value is ModuleKey;
export declare function isPermission(value: string): boolean;
export declare function isSensitivePermission(value: string): boolean;
export interface ParsedPermission {
    readonly module: ModuleKey;
    readonly resource: string;
    readonly action: string;
}
/** Returns null for anything not in the catalog — never a guess. */
export declare function parsePermission(value: string): ParsedPermission | null;
export declare function modulePermissions(module: ModuleKey): readonly string[];
/** Module grants WITHOUT any sensitive permission. */
export declare function moduleBasePermissions(module: ModuleKey): readonly string[];
/** Read/list only — used for read-only roles such as Auditor. */
export declare function moduleReadPermissions(module: ModuleKey): readonly string[];
//# sourceMappingURL=catalog.d.ts.map