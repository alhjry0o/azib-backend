// Pure evaluation. Returns violation CODES; the service turns them into errors.
// `elevated` and privileged roles are recorded but NEVER grant a bypass.
import { ADMIN_ROLES, isPrivilegedRole } from '../permissions/roles.js';
import { rulesForAction } from './rules.js';
/** Every default role except Auditor is executive for the exclusivity rule. */
export const EXECUTIVE_ROLES = Object.freeze(ADMIN_ROLES.filter((role) => role !== 'auditor'));
function applies(rule, input) {
    switch (rule.kind) {
        case 'distinct-actors':
            if (!input.makerId)
                return true;
            return input.makerId === input.actorId;
        case 'exclusive-role':
            return (input.actorRoles.includes('auditor') &&
                input.actorRoles.some((role) => EXECUTIVE_ROLES.includes(role)));
        case 'two-person': {
            const privileged = input.targetRole === null || input.targetRole === undefined
                ? true
                : isPrivilegedRole(input.targetRole);
            if (!privileged)
                return false;
            if (!input.secondApproverId)
                return true;
            return input.secondApproverId === input.actorId;
        }
        case 'conflict-self':
            return Boolean(input.subjectId) && input.subjectId === input.actorId;
        case 'conflict-related':
            return (Boolean(input.subjectId) &&
                (input.relatedPartyIds ?? []).includes(input.subjectId ?? ''));
        default:
            return false;
    }
}
export function evaluateSod(input) {
    if (!input.actorId) {
        return Object.freeze([{ ruleId: 'actor-required', code: 'ACTOR_REQUIRED' }]);
    }
    const out = [];
    for (const rule of rulesForAction(input.action)) {
        if (applies(rule, input))
            out.push(Object.freeze({ ruleId: rule.id, code: rule.code }));
    }
    return Object.freeze(out);
}
export function isSodClean(input) {
    return evaluateSod(input).length === 0;
}
//# sourceMappingURL=evaluate.js.map