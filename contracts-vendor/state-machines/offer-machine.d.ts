import type { Result } from '../result.js';
import type { OfferStatus } from '../types/domain.js';
export declare const OFFER_STATUSES: readonly ["draft", "in_review", "approved", "active", "expired", "rejected", "cancelled"];
export type OfferWorkflowStatus = (typeof OFFER_STATUSES)[number];
export type OfferActor = 'partner_owner' | 'reviewer' | 'system';
export interface OfferTransition {
    readonly from: OfferWorkflowStatus;
    readonly to: OfferWorkflowStatus;
    readonly actor: OfferActor;
}
export declare const OFFER_TRANSITIONS: readonly OfferTransition[];
export declare function isOfferWorkflowStatus(value: string): value is OfferWorkflowStatus;
export declare function toOfferWorkflowStatus(status: OfferStatus): OfferWorkflowStatus;
export declare function isOfferTerminal(status: OfferWorkflowStatus): boolean;
export declare function canOfferTransition(from: OfferWorkflowStatus, to: OfferWorkflowStatus, actor?: OfferActor): boolean;
export declare function nextOfferStatuses(from: OfferWorkflowStatus, actor?: OfferActor): readonly OfferWorkflowStatus[];
export declare function assertOfferTransition(from: OfferWorkflowStatus, to: OfferWorkflowStatus, actor?: OfferActor): Result<OfferWorkflowStatus>;
/** The client may never write 'expired' — it is a system-derived state. */
export declare function isClientWritableOfferStatus(to: OfferWorkflowStatus): boolean;
//# sourceMappingURL=offer-machine.d.ts.map