/**
 * AppError — تصنيف موحّد لأخطاء التطبيق.
 *
 * القواعد:
 * - `kind` هو التصنيف العام (للاتخاذ الآلي).
 * - `i18nKey` هو مفتاح الترجمة للعرض للمستخدم.
 * - `meta` للمعلومات التشخيصية (لا تُعرض للمستخدم مباشرة).
 * - لا ترمِ AppError مباشرة من داخل components. أعِدها كـ Result.
 */
export type AppErrorKind = 'Network' | 'Auth' | 'Forbidden' | 'Validation' | 'NotFound' | 'Conflict' | 'NotConnected' | 'Unknown';
export interface AppErrorMeta {
    /** كود داخلي اختياري (مثل 'PROFILE_MISSING'). */
    readonly code?: string;
    /** حالة HTTP إن أتت من طبقة شبكة. */
    readonly httpStatus?: number;
    /** حقول إضافية تشخيصية — لا تُعرض للمستخدم. */
    readonly context?: Readonly<Record<string, unknown>>;
    /** السبب الأصلي (خطأ JS أو AppError آخر). */
    readonly cause?: unknown;
}
export declare class AppError {
    readonly kind: AppErrorKind;
    readonly i18nKey: string;
    readonly meta: AppErrorMeta;
    private constructor();
    static network(meta?: AppErrorMeta): AppError;
    static auth(meta?: AppErrorMeta): AppError;
    static forbidden(meta?: AppErrorMeta): AppError;
    static validation(meta?: AppErrorMeta): AppError;
    static notFound(meta?: AppErrorMeta): AppError;
    static conflict(meta?: AppErrorMeta): AppError;
    static notConnected(meta?: AppErrorMeta): AppError;
    static unknown(meta?: AppErrorMeta): AppError;
    static fromKind(kind: AppErrorKind, meta?: AppErrorMeta): AppError;
    /** للعرض في سجلات التشخيص فقط. لا تُعرض للمستخدم. */
    toString(): string;
    toJSON(): {
        kind: AppErrorKind;
        i18nKey: string;
        code: string | null;
        httpStatus: number | null;
        context: Record<string, unknown> | null;
    };
}
/** يحوّل أي `unknown` مُلتقَط إلى AppError. مفيد في catch blocks. */
export declare function toAppError(caught: unknown): AppError;
//# sourceMappingURL=errors.d.ts.map