import type { AdvisoryEvaluation, ApplicationPayload, EvaluationComponent } from '../types/application.js';
import { type DedupSignals } from './flags.js';
import type { EligibilityRules } from './rules.types.js';
export interface ScoringInput {
    readonly payload: ApplicationPayload;
    readonly requestedAmount: number;
    readonly priorAssistanceCount: number;
    readonly signals?: DedupSignals;
    readonly now?: Date;
}
/** Six normalized components. Exported so boundary tables can test each one. */
export declare function computeComponents(payload: ApplicationPayload, rules: EligibilityRules): readonly EvaluationComponent[];
export declare function scoreApplication(input: ScoringInput, rules: EligibilityRules): AdvisoryEvaluation;
//# sourceMappingURL=score-application.d.ts.map