const I18N_KEYS = {
    Network: 'errors.network',
    Auth: 'errors.auth',
    Forbidden: 'errors.forbidden',
    Validation: 'errors.validation',
    NotFound: 'errors.notFound',
    Conflict: 'errors.conflict',
    NotConnected: 'errors.notConnected',
    Unknown: 'errors.unknown',
};
export class AppError {
    kind;
    i18nKey;
    meta;
    constructor(kind, meta) {
        this.kind = kind;
        this.i18nKey = I18N_KEYS[kind];
        this.meta = meta;
        Object.freeze(this.meta);
        Object.freeze(this);
    }
    static network(meta = {}) {
        return new AppError('Network', meta);
    }
    static auth(meta = {}) {
        return new AppError('Auth', meta);
    }
    static forbidden(meta = {}) {
        return new AppError('Forbidden', meta);
    }
    static validation(meta = {}) {
        return new AppError('Validation', meta);
    }
    static notFound(meta = {}) {
        return new AppError('NotFound', meta);
    }
    static conflict(meta = {}) {
        return new AppError('Conflict', meta);
    }
    static notConnected(meta = {}) {
        return new AppError('NotConnected', meta);
    }
    static unknown(meta = {}) {
        return new AppError('Unknown', meta);
    }
    static fromKind(kind, meta = {}) {
        return new AppError(kind, meta);
    }
    /** للعرض في سجلات التشخيص فقط. لا تُعرض للمستخدم. */
    toString() {
        return `AppError(${this.kind}, code=${this.meta.code ?? '-'})`;
    }
    toJSON() {
        return {
            kind: this.kind,
            i18nKey: this.i18nKey,
            code: this.meta.code ?? null,
            httpStatus: this.meta.httpStatus ?? null,
            context: this.meta.context ? { ...this.meta.context } : null,
        };
    }
}
/** يحوّل أي `unknown` مُلتقَط إلى AppError. مفيد في catch blocks. */
export function toAppError(caught) {
    if (caught instanceof AppError)
        return caught;
    if (caught instanceof Error) {
        const msg = caught.message.toLowerCase();
        if (msg.includes('network') || msg.includes('fetch')) {
            return AppError.network({ cause: caught });
        }
        return AppError.unknown({ cause: caught });
    }
    return AppError.unknown({ cause: caught });
}
//# sourceMappingURL=errors.js.map