import type { ApplicationPayload, EvaluationFlag } from '../types/application.js';
import type { EligibilityRules } from './rules.types.js';
export interface DedupSignals {
    readonly identityDuplicate: boolean;
    readonly phoneDuplicate: boolean;
    readonly documentReused: boolean;
    /** Submissions by the same applicant inside the configured window. */
    readonly recentSubmissionCount: number;
}
export declare const EMPTY_DEDUP_SIGNALS: DedupSignals;
export interface FlagInput {
    readonly payload: ApplicationPayload;
    readonly signals: DedupSignals;
}
export declare function obligationsTotal(payload: ApplicationPayload): number;
export declare function detectFlags(input: FlagInput, rules: EligibilityRules): readonly EvaluationFlag[];
//# sourceMappingURL=flags.d.ts.map