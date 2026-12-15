export declare const ADMIN_ROLES: readonly ["super_admin", "platform_admin", "operations_manager", "assistance_reviewer", "financial_reviewer", "finance_officer", "partner_manager", "wedding_manager", "content_manager", "volunteer_manager", "customer_support", "auditor"];
export type AdminRole = (typeof ADMIN_ROLES)[number];
export declare function isAdminRole(value: string): value is AdminRole;
/**
 * super_admin holds governance, NOT operational decision/approval: casting a
 * vote or approving a disbursement stays with the reviewer/finance roles so
 * separation of duties cannot be collapsed by a single account.
 */
export declare const ROLE_GRANTS: Readonly<Record<AdminRole, readonly string[]>>;
/** Roles holding at least one sensitive permission — the two-person rule set. */
export declare const PRIVILEGED_ROLES: readonly AdminRole[];
export declare function isPrivilegedRole(value: string): boolean;
/** Unknown roles contribute nothing (deny by default). Output is deduped+sorted. */
export declare function permissionsForRoles(roles: readonly string[]): readonly string[];
export declare function hasPermission(permissions: readonly string[], id: string): boolean;
export declare function sensitiveGrantsOf(role: AdminRole): readonly string[];
export declare const SENSITIVE_COUNT: 10;
//# sourceMappingURL=roles.d.ts.map