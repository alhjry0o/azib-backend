/**
 * Result<T, E> — نمط بديل للاستثناءات في حدود الإجراءات الداخلية.
 *
 * القاعدة: استخدم Result داخل repositories و adapters.
 * لا تستخدم Result داخل React components مباشرة (استخدم isLoading/error).
 *
 * `E` افتراضياً هو `AppError`، لكنه عام لاستخدامه مع أنواع أخرى في المستقبل.
 */
import type { AppError } from './errors.js';
export type Result<T, E = AppError> = {
    readonly ok: true;
    readonly value: T;
} | {
    readonly ok: false;
    readonly error: E;
};
export declare function ok<T>(value: T): Result<T, never>;
export declare function err<E>(error: E): Result<never, E>;
export declare function isOk<T, E>(r: Result<T, E>): r is {
    ok: true;
    value: T;
};
export declare function isErr<T, E>(r: Result<T, E>): r is {
    ok: false;
    error: E;
};
export declare function map<T, U, E>(r: Result<T, E>, fn: (value: T) => U): Result<U, E>;
export declare function mapErr<T, E, F>(r: Result<T, E>, fn: (error: E) => F): Result<T, F>;
export declare function unwrapOr<T, E>(r: Result<T, E>, fallback: T): T;
/**
 * mapAsync — يأخذ قيمة T ويعيد Promise<U>، ويغلّفها في Result.
 * الاستخدام: سلسلة async operations داخل service دون رمي استثناءات.
 */
export declare function mapAsync<T, U, E>(r: Result<T, E>, fn: (value: T) => Promise<U>): Promise<Result<U, E>>;
/**
 * tryAsync — يشغّل دالة async ويعيد Result.
 * الأخطاء التي تُرمى تُحوَّل عبر `onError` (يجب أن ينتج AppError أو نوع E).
 */
export declare function tryAsync<T, E>(fn: () => Promise<T>, onError: (caught: unknown) => E): Promise<Result<T, E>>;
//# sourceMappingURL=result.d.ts.map