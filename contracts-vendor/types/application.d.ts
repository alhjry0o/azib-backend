export type EmploymentStatus = 'employed' | 'self_employed' | 'irregular' | 'unemployed';
export type IncomeSource = 'salary' | 'business' | 'daily_wage' | 'none';
export type EngagementStatus = 'official_engagement' | 'serious_family_approval';
export type EngagementProofType = 'engagement_certificate' | 'family_letter' | 'guardian_statement';
export type ApplicationDocumentKind = 'identity' | 'income_proof' | 'engagement_proof' | 'other';
export interface ApplicantInfo {
    readonly governorateId: string;
    readonly districtId: string | null;
    readonly birthYear: number;
    readonly householdSize: number;
    /** Pseudonymous fingerprints. Raw id / phone are never stored. */
    readonly identityHash: string;
    readonly phoneHash: string;
}
export interface IncomeInfo {
    readonly employmentStatus: EmploymentStatus;
    readonly incomeSource: IncomeSource;
    readonly monthlyIncome: number;
    readonly stabilityMonths: number;
}
export interface AssetsInfo {
    readonly availableAssets: number;
    readonly restrictedAssets: number;
    readonly unreceivedInheritance: number;
    readonly savings: number;
}
export interface ObligationsInfo {
    readonly monthlyRent: number;
    readonly monthlyDebtPayments: number;
    readonly monthlyEssentials: number;
    readonly dependentsCount: number;
}
export interface EngagementInfo {
    readonly engagementStatus: EngagementStatus;
    readonly engagementProofType: EngagementProofType;
}
export interface ApplicationDocument {
    readonly id: string;
    readonly kind: ApplicationDocumentKind;
    readonly fileId: string;
    readonly fileName: string;
    readonly mimeType: string;
    readonly size: number;
    readonly sha256: string;
    readonly uploadedAt: string;
}
export interface Declarations {
    readonly truthful: boolean;
    readonly verificationConsent: boolean;
    readonly processingConsent: boolean;
    readonly publicationConsent: boolean;
}
export interface ApplicationPayload {
    readonly applicant: ApplicantInfo;
    readonly income: IncomeInfo;
    readonly assets: AssetsInfo;
    readonly obligations: ObligationsInfo;
    readonly engagement: EngagementInfo;
    readonly documents: readonly ApplicationDocument[];
    readonly declarations: Declarations;
}
export interface EvaluationGate {
    readonly key: string;
    readonly passed: boolean;
    readonly reasonKey: string;
}
export interface EvaluationComponent {
    readonly key: string;
    readonly weight: number;
    readonly normalized: number;
    readonly points: number;
    readonly explanationKey: string;
}
export interface EvaluationFlag {
    readonly key: string;
    readonly labelKey: string;
}
/** Advisory only. Never a decision. */
export interface AdvisoryEvaluation {
    readonly ruleVersion: string;
    readonly advisory: true;
    readonly gatePassed: boolean;
    readonly gates: readonly EvaluationGate[];
    readonly breakdown: readonly EvaluationComponent[];
    readonly totalScore: number;
    readonly bandId: string;
    readonly bandLabelKey: string;
    readonly recommendationKey: string;
    readonly flags: readonly EvaluationFlag[];
    readonly evaluatedAt: string;
}
//# sourceMappingURL=application.d.ts.map