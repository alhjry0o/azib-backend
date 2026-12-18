export type DataOrigin = 'demo' | 'real';
export interface BaseEntity {
    readonly id: string;
    readonly createdAt: string;
    readonly updatedAt: string;
    readonly dataOrigin: DataOrigin;
}
export type PartnerStatus = 'draft' | 'verified' | 'suspended' | 'pending_verification' | 'rejected' | 'expired';
export type OfferStatus = 'draft' | 'active' | 'expired' | 'in_review' | 'approved' | 'rejected' | 'cancelled';
/** 'claimed' is a read-only legacy alias of 'handed_over'. */
export type SoukStatus = 'available' | 'reserved' | 'claimed' | 'draft' | 'pending_review' | 'handed_over' | 'withdrawn' | 'expired' | 'rejected';
export type SoukRequestStatus = 'pending' | 'accepted' | 'rejected' | 'cancelled' | 'handed_over';
export type JobStatus = 'draft' | 'open' | 'closed' | 'pending_review' | 'expired' | 'rejected';
export type JobApplicationStatus = 'submitted' | 'viewed' | 'shortlisted' | 'rejected' | 'hired' | 'withdrawn';
export type VolunteerTaskStatus = 'assigned' | 'accepted' | 'declined' | 'completed' | 'reviewed' | 'cancelled';
/** 'closed' is a read-only legacy alias of 'planning'. */
export type WeddingStatus = 'draft' | 'open' | 'closed' | 'completed' | 'planning' | 'agreed' | 'cancelled';
export type SplitMode = 'equal' | 'weighted' | 'custom';
export type PlanCategory = 'mahr' | 'housing' | 'furniture' | 'appliances' | 'clothing' | 'gold' | 'ceremony' | 'photography' | 'hospitality' | 'extra';
export interface BudgetLine {
    readonly id: string;
    readonly category: PlanCategory;
    /** Template-driven label (i18n key). */
    readonly labelKey?: string | null;
    /** User-authored label for custom lines. */
    readonly label?: string | null;
    /** Whole YER, safe integer, non-negative. */
    readonly amount: number;
}
/** Discovery projection shape. No member identities are carried here. */
export interface Wedding extends BaseEntity {
    readonly titleKey: string;
    readonly scheduledDate: string;
    readonly capacity: number;
    readonly status: WeddingStatus;
    readonly title?: string | null;
    readonly description?: string | null;
    readonly organizerId?: string | null;
    readonly coOrganizerIds?: readonly string[];
    readonly governorateId?: string | null;
    readonly districtId?: string | null;
    readonly city?: string | null;
    readonly alternateDate?: string | null;
    readonly targetCount?: number | null;
    readonly descriptionKey?: string | null;
    readonly withdrawalPolicyVersion?: string | null;
    readonly maxGroupSize?: number | null;
    readonly budgetVersion?: number | null;
    readonly agreementId?: string | null;
    readonly cancellationReasonKey?: string | null;
}
//# sourceMappingURL=domain.d.ts.map