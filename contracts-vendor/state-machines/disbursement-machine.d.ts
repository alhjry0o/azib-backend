import type { Result } from '../result.js';
import type { DisbursementActor, DisbursementStatus } from '../enums/disbursement.js';
export declare const DISBURSEMENT_STATUSES: readonly ["proposed", "approved", "paid_recorded", "confirmed", "disputed", "rejected"];
export type DisbursementWorkflowStatus = (typeof DISBURSEMENT_STATUSES)[number];
export interface DisbursementTransition {
    readonly from: DisbursementWorkflowStatus;
    readonly to: DisbursementWorkflowStatus;
    readonly actor: DisbursementActor;
}
export declare const DISBURSEMENT_TRANSITIONS: readonly DisbursementTransition[];
export declare function isDisbursementWorkflowStatus(value: string): value is DisbursementWorkflowStatus;
/** Legacy 'pending' → proposed. 'confirmed' now means beneficiary confirmation. */
export declare function toDisbursementWorkflowStatus(status: DisbursementStatus): DisbursementWorkflowStatus;
export declare function isDisbursementTerminal(status: DisbursementWorkflowStatus): boolean;
export declare function canDisbursementTransition(from: DisbursementWorkflowStatus, to: DisbursementWorkflowStatus, actor?: DisbursementActor): boolean;
export declare function nextDisbursementStatuses(from: DisbursementWorkflowStatus, actor?: DisbursementActor): readonly DisbursementWorkflowStatus[];
export declare function assertDisbursementTransition(from: DisbursementWorkflowStatus, to: DisbursementWorkflowStatus, actor?: DisbursementActor): Result<DisbursementWorkflowStatus>;
//# sourceMappingURL=disbursement-machine.d.ts.map