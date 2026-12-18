import type { ApplicationPayload, EvaluationGate } from '../types/application.js';
import type { EligibilityRules } from './rules.types.js';
export interface GateInput {
    readonly payload: ApplicationPayload;
    readonly priorAssistanceCount: number;
}
export declare function evaluateGates(input: GateInput, rules: EligibilityRules): readonly EvaluationGate[];
export declare function allGatesPassed(gates: readonly EvaluationGate[]): boolean;
//# sourceMappingURL=gates.d.ts.map