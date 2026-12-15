export interface ReasonRequired {
    readonly reasonKey: string;
}
export declare function isReasonKey(value: string): boolean;
/** Returns null on anything that is not a namespaced i18n key. */
export declare function makeReason(value: string): ReasonRequired | null;
//# sourceMappingURL=reason-required.d.ts.map