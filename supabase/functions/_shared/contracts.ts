// Single import point for the vendored contracts. Exactly ten modules exist in
// contracts-vendor; the three barrels were deliberately NOT vendored.
export {
  ADMIN_ROLES,
  PERMISSIONS,
  ROLE_GRANTS,
  SENSITIVE_PERMISSIONS,
  hasPermission,
  isAdminRole,
  isPermission,
  isSensitivePermission,
  parsePermission,
  permissionsForRoles,
} from '../../../contracts-vendor/permissions/index.js';

export {
  SOD_ACTIONS,
  SOD_RULES,
  evaluateSod,
  isSodClean,
} from '../../../contracts-vendor/sod/index.js';

export { isReasonKey, makeReason } from '../../../contracts-vendor/dto/reason-required.js';

export { DataOriginSchema, IdSchema } from '../../../contracts-vendor/schemas/common.js';

export { AppendAdminAuditEventInputSchema } from '../../../contracts-vendor/schemas/admin/audit-event.js';

export { PublishAdminSettingsPolicyInputSchema } from '../../../contracts-vendor/schemas/admin/settings-policy.js';
