import { type AdminRole } from '../permissions/roles.js';
import { type SodAction } from './rules.js';
/** Every default role except Auditor is executive for the exclusivity rule. */
export declare const EXECUTIVE_ROLES: readonly AdminRole[];
export interface SodInput {
    readonly action: SodAction;
    readonly actorId: string;
    readonly actorRoles: readonly string[];
    /** Who proposed the record being approved. */
    readonly makerId?: string | null;
    /** Second approver for a privileged role grant. */
    readonly secondApproverId?: string | null;
    /** The person the record is about (applicant / beneficiary). */
    readonly subjectId?: string | null;
    /** Ids related to the ACTOR (family, business, personal tie). */
    readonly relatedPartyIds?: readonly string[];
    /** Privileged target role for a grant. */
    readonly targetRole?: string | null;
    /** JIT elevation. Recorded, never a bypass. */
    readonly elevated?: boolean;
}
export interface SodViolation {
    readonly ruleId: string;
    readonly code: string;
}
export declare function evaluateSod(input: SodInput): readonly SodViolation[];
export declare function isSodClean(input: SodInput): boolean;
//# sourceMappingURL=evaluate.d.ts.map