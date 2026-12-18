import { type Result } from '../result.js';
import type { ApplicationStatus } from '../enums/application-status.js';
/** Maker and Checker must be different people; a missing maker cannot be separated. */
export declare function assertDistinctMakerChecker(makerId: string | null | undefined, checkerId: string): Result<void>;
export declare function assertProofReference(reference: string | null | undefined): Result<string>;
export declare function assertPositiveIntegerAmount(amount: number): Result<number>;
/** Cumulative disbursements may never exceed the approved requested amount. */
export declare function assertAmountWithinCap(existingTotal: number, amount: number, cap: number): Result<void>;
/** HRD invariant: a live disbursement requires approved, closed or suspended. */
export declare const DISBURSABLE_APPLICATION_STATUSES: readonly ApplicationStatus[];
export declare function assertApplicationDisbursable(status: ApplicationStatus): Result<void>;
/** Rejected proposals do not consume the cap. */
export declare function committedTotal(rows: readonly {
    readonly amount: number;
    readonly status: string;
}[]): number;
//# sourceMappingURL=guards.d.ts.map