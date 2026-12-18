export function ok(value) {
    return { ok: true, value };
}
export function err(error) {
    return { ok: false, error };
}
export function isOk(r) {
    return r.ok;
}
export function isErr(r) {
    return !r.ok;
}
export function map(r, fn) {
    return r.ok ? { ok: true, value: fn(r.value) } : r;
}
export function mapErr(r, fn) {
    return r.ok ? r : { ok: false, error: fn(r.error) };
}
export function unwrapOr(r, fallback) {
    return r.ok ? r.value : fallback;
}
/**
 * mapAsync — يأخذ قيمة T ويعيد Promise<U>، ويغلّفها في Result.
 * الاستخدام: سلسلة async operations داخل service دون رمي استثناءات.
 */
export async function mapAsync(r, fn) {
    if (!r.ok)
        return r;
    return { ok: true, value: await fn(r.value) };
}
/**
 * tryAsync — يشغّل دالة async ويعيد Result.
 * الأخطاء التي تُرمى تُحوَّل عبر `onError` (يجب أن ينتج AppError أو نوع E).
 */
export async function tryAsync(fn, onError) {
    try {
        return { ok: true, value: await fn() };
    }
    catch (caught) {
        return { ok: false, error: onError(caught) };
    }
}
//# sourceMappingURL=result.js.map