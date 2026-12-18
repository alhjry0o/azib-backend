import { z } from 'zod';
export declare const EmploymentStatusSchema: z.ZodEnum<{
    employed: "employed";
    self_employed: "self_employed";
    irregular: "irregular";
    unemployed: "unemployed";
}>;
export declare const IncomeSourceSchema: z.ZodEnum<{
    salary: "salary";
    business: "business";
    daily_wage: "daily_wage";
    none: "none";
}>;
export declare const EngagementStatusSchema: z.ZodEnum<{
    official_engagement: "official_engagement";
    serious_family_approval: "serious_family_approval";
}>;
export declare const EngagementProofTypeSchema: z.ZodEnum<{
    engagement_certificate: "engagement_certificate";
    family_letter: "family_letter";
    guardian_statement: "guardian_statement";
}>;
export declare const ApplicationDocumentKindSchema: z.ZodEnum<{
    identity: "identity";
    income_proof: "income_proof";
    engagement_proof: "engagement_proof";
    other: "other";
}>;
export declare const ApplicantInfoSchema: z.ZodObject<{
    governorateId: z.ZodString;
    districtId: z.ZodNullable<z.ZodString>;
    birthYear: z.ZodNumber;
    householdSize: z.ZodNumber;
    identityHash: z.ZodString;
    phoneHash: z.ZodString;
}, z.core.$strip>;
export declare const IncomeInfoSchema: z.ZodObject<{
    employmentStatus: z.ZodEnum<{
        employed: "employed";
        self_employed: "self_employed";
        irregular: "irregular";
        unemployed: "unemployed";
    }>;
    incomeSource: z.ZodEnum<{
        salary: "salary";
        business: "business";
        daily_wage: "daily_wage";
        none: "none";
    }>;
    monthlyIncome: z.ZodNumber;
    stabilityMonths: z.ZodNumber;
}, z.core.$strip>;
export declare const AssetsInfoSchema: z.ZodObject<{
    availableAssets: z.ZodNumber;
    restrictedAssets: z.ZodNumber;
    unreceivedInheritance: z.ZodNumber;
    savings: z.ZodNumber;
}, z.core.$strip>;
export declare const ObligationsInfoSchema: z.ZodObject<{
    monthlyRent: z.ZodNumber;
    monthlyDebtPayments: z.ZodNumber;
    monthlyEssentials: z.ZodNumber;
    dependentsCount: z.ZodNumber;
}, z.core.$strip>;
export declare const EngagementInfoSchema: z.ZodObject<{
    engagementStatus: z.ZodEnum<{
        official_engagement: "official_engagement";
        serious_family_approval: "serious_family_approval";
    }>;
    engagementProofType: z.ZodEnum<{
        engagement_certificate: "engagement_certificate";
        family_letter: "family_letter";
        guardian_statement: "guardian_statement";
    }>;
}, z.core.$strip>;
export declare const ApplicationDocumentSchema: z.ZodObject<{
    id: z.ZodString;
    kind: z.ZodEnum<{
        identity: "identity";
        income_proof: "income_proof";
        engagement_proof: "engagement_proof";
        other: "other";
    }>;
    fileId: z.ZodString;
    fileName: z.ZodString;
    mimeType: z.ZodString;
    size: z.ZodNumber;
    sha256: z.ZodString;
    uploadedAt: z.ZodString;
}, z.core.$strip>;
export declare const DeclarationsSchema: z.ZodObject<{
    truthful: z.ZodBoolean;
    verificationConsent: z.ZodBoolean;
    processingConsent: z.ZodBoolean;
    publicationConsent: z.ZodBoolean;
}, z.core.$strip>;
export declare const ApplicationPayloadSchema: z.ZodObject<{
    applicant: z.ZodObject<{
        governorateId: z.ZodString;
        districtId: z.ZodNullable<z.ZodString>;
        birthYear: z.ZodNumber;
        householdSize: z.ZodNumber;
        identityHash: z.ZodString;
        phoneHash: z.ZodString;
    }, z.core.$strip>;
    income: z.ZodObject<{
        employmentStatus: z.ZodEnum<{
            employed: "employed";
            self_employed: "self_employed";
            irregular: "irregular";
            unemployed: "unemployed";
        }>;
        incomeSource: z.ZodEnum<{
            salary: "salary";
            business: "business";
            daily_wage: "daily_wage";
            none: "none";
        }>;
        monthlyIncome: z.ZodNumber;
        stabilityMonths: z.ZodNumber;
    }, z.core.$strip>;
    assets: z.ZodObject<{
        availableAssets: z.ZodNumber;
        restrictedAssets: z.ZodNumber;
        unreceivedInheritance: z.ZodNumber;
        savings: z.ZodNumber;
    }, z.core.$strip>;
    obligations: z.ZodObject<{
        monthlyRent: z.ZodNumber;
        monthlyDebtPayments: z.ZodNumber;
        monthlyEssentials: z.ZodNumber;
        dependentsCount: z.ZodNumber;
    }, z.core.$strip>;
    engagement: z.ZodObject<{
        engagementStatus: z.ZodEnum<{
            official_engagement: "official_engagement";
            serious_family_approval: "serious_family_approval";
        }>;
        engagementProofType: z.ZodEnum<{
            engagement_certificate: "engagement_certificate";
            family_letter: "family_letter";
            guardian_statement: "guardian_statement";
        }>;
    }, z.core.$strip>;
    documents: z.ZodArray<z.ZodObject<{
        id: z.ZodString;
        kind: z.ZodEnum<{
            identity: "identity";
            income_proof: "income_proof";
            engagement_proof: "engagement_proof";
            other: "other";
        }>;
        fileId: z.ZodString;
        fileName: z.ZodString;
        mimeType: z.ZodString;
        size: z.ZodNumber;
        sha256: z.ZodString;
        uploadedAt: z.ZodString;
    }, z.core.$strip>>;
    declarations: z.ZodObject<{
        truthful: z.ZodBoolean;
        verificationConsent: z.ZodBoolean;
        processingConsent: z.ZodBoolean;
        publicationConsent: z.ZodBoolean;
    }, z.core.$strip>;
}, z.core.$strip>;
export declare const EvaluationGateSchema: z.ZodObject<{
    key: z.ZodString;
    passed: z.ZodBoolean;
    reasonKey: z.ZodString;
}, z.core.$strip>;
export declare const EvaluationComponentSchema: z.ZodObject<{
    key: z.ZodString;
    weight: z.ZodNumber;
    normalized: z.ZodNumber;
    points: z.ZodNumber;
    explanationKey: z.ZodString;
}, z.core.$strip>;
export declare const EvaluationFlagSchema: z.ZodObject<{
    key: z.ZodString;
    labelKey: z.ZodString;
}, z.core.$strip>;
export declare const AdvisoryEvaluationSchema: z.ZodObject<{
    ruleVersion: z.ZodString;
    advisory: z.ZodLiteral<true>;
    gatePassed: z.ZodBoolean;
    gates: z.ZodArray<z.ZodObject<{
        key: z.ZodString;
        passed: z.ZodBoolean;
        reasonKey: z.ZodString;
    }, z.core.$strip>>;
    breakdown: z.ZodArray<z.ZodObject<{
        key: z.ZodString;
        weight: z.ZodNumber;
        normalized: z.ZodNumber;
        points: z.ZodNumber;
        explanationKey: z.ZodString;
    }, z.core.$strip>>;
    totalScore: z.ZodNumber;
    bandId: z.ZodString;
    bandLabelKey: z.ZodString;
    recommendationKey: z.ZodString;
    flags: z.ZodArray<z.ZodObject<{
        key: z.ZodString;
        labelKey: z.ZodString;
    }, z.core.$strip>>;
    evaluatedAt: z.ZodString;
}, z.core.$strip>;
export declare const InfoRequestItemSchema: z.ZodObject<{
    fieldKey: z.ZodString;
    reasonKey: z.ZodString;
}, z.core.$strip>;
export declare const InfoRequestSchema: z.ZodObject<{
    items: z.ZodArray<z.ZodObject<{
        fieldKey: z.ZodString;
        reasonKey: z.ZodString;
    }, z.core.$strip>>;
    requestedAt: z.ZodString;
    reviewerId: z.ZodNullable<z.ZodString>;
}, z.core.$strip>;
export declare const ReviewDecisionSchema: z.ZodObject<{
    outcome: z.ZodEnum<{
        rejected: "rejected";
        approved: "approved";
    }>;
    reasonKeys: z.ZodArray<z.ZodString>;
    reviewerId: z.ZodString;
    decidedAt: z.ZodString;
    note: z.ZodNullable<z.ZodString>;
}, z.core.$strip>;
export declare const AppealResolutionSchema: z.ZodObject<{
    outcome: z.ZodEnum<{
        rejected: "rejected";
        approved: "approved";
    }>;
    reasonKeys: z.ZodArray<z.ZodString>;
    reviewerId: z.ZodString;
    decidedAt: z.ZodString;
}, z.core.$strip>;
export declare const AppealRecordSchema: z.ZodObject<{
    submittedAt: z.ZodString;
    statement: z.ZodString;
    documentIds: z.ZodArray<z.ZodString>;
    status: z.ZodEnum<{
        pending: "pending";
        resolved: "resolved";
    }>;
    resolution: z.ZodNullable<z.ZodObject<{
        outcome: z.ZodEnum<{
            rejected: "rejected";
            approved: "approved";
        }>;
        reasonKeys: z.ZodArray<z.ZodString>;
        reviewerId: z.ZodString;
        decidedAt: z.ZodString;
    }, z.core.$strip>>;
}, z.core.$strip>;
export declare const PublicationConsentRecordSchema: z.ZodObject<{
    grantedAt: z.ZodString;
    revokedAt: z.ZodNullable<z.ZodString>;
    version: z.ZodString;
}, z.core.$strip>;
export type ApplicationPayloadInput = z.infer<typeof ApplicationPayloadSchema>;
//# sourceMappingURL=application-payload.d.ts.map