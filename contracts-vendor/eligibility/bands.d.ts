import type { EligibilityBand, EligibilityRules } from './rules.types.js';
export declare const GATE_FAILED_BAND_ID = "gates_failed";
export declare const GATE_FAILED_LABEL_KEY = "assistance:bands.gatesFailed";
export declare const GATE_FAILED_RECOMMENDATION_KEY = "assistance:recommendations.humanReview";
export declare function resolveBand(score: number, rules: EligibilityRules): EligibilityBand;
//# sourceMappingURL=bands.d.ts.map