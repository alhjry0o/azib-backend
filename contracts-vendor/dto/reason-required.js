const KEY_RE = /^[a-z][a-z0-9_-]*:[A-Za-z0-9_.-]+$/;
export function isReasonKey(value) {
    return KEY_RE.test(value.trim());
}
/** Returns null on anything that is not a namespaced i18n key. */
export function makeReason(value) {
    const trimmed = value.trim();
    if (!isReasonKey(trimmed))
        return null;
    return Object.freeze({ reasonKey: trimmed });
}
//# sourceMappingURL=reason-required.js.map