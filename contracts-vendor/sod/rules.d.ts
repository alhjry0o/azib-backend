export declare const SOD_ACTIONS: readonly ["disbursement.approve", "review.cast_vote", "export.approve", "role.grant"];
export type SodAction = (typeof SOD_ACTIONS)[number];
export type SodRuleKind = 'distinct-actors' | 'exclusive-role' | 'two-person' | 'conflict-self' | 'conflict-related';
export interface SodRule {
    readonly id: string;
    readonly kind: SodRuleKind;
    readonly actions: readonly SodAction[] | 'any';
    readonly code: string;
    /** Always false — kept as data so a future ADR must change it explicitly. */
    readonly allowOverride: false;
}
export declare const SOD_RULES: readonly SodRule[];
export declare function isSodAction(value: string): value is SodAction;
export declare function rulesForAction(action: SodAction): readonly SodRule[];
//# sourceMappingURL=rules.d.ts.map