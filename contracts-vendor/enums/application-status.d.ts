export declare const APPLICATION_STATUSES: readonly ["draft", "submitted", "under_review", "info_required", "committee_review", "approved", "rejected", "waitlisted", "suspended", "withdrawn", "closed"];
export type ApplicationStatus = (typeof APPLICATION_STATUSES)[number];
export interface ApplicationTransition {
    readonly from: ApplicationStatus;
    readonly to: ApplicationStatus;
}
export declare const APPLICATION_TRANSITIONS: readonly ApplicationTransition[];
/** Reopening a decided request requires an explicit privilege. */
export declare const PRIVILEGED_APPLICATION_TRANSITIONS: readonly ApplicationTransition[];
export declare const TERMINAL_APPLICATION_STATUSES: readonly ApplicationStatus[];
export declare function isApplicationStatus(value: string): value is ApplicationStatus;
export declare function isApplicationTerminal(status: ApplicationStatus): boolean;
export declare function canApplicationTransition(from: ApplicationStatus, to: ApplicationStatus): boolean;
export declare function nextApplicationStatuses(from: ApplicationStatus): readonly ApplicationStatus[];
export declare function requiresPrivilege(from: ApplicationStatus, to: ApplicationStatus): boolean;
//# sourceMappingURL=application-status.d.ts.map