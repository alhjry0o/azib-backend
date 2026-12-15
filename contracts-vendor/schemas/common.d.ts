import { z } from 'zod';
export declare const IdSchema: z.ZodString;
export declare const IsoDateSchema: z.ZodString;
export declare const DataOriginSchema: z.ZodEnum<{
    demo: "demo";
    real: "real";
}>;
export declare const CurrencySchema: z.ZodLiteral<"YER">;
export declare function PagedResultSchema<T extends z.ZodTypeAny>(item: T): z.ZodObject<{
    items: z.ZodArray<T>;
    total: z.ZodNumber;
    limit: z.ZodNumber;
    offset: z.ZodNumber;
}, z.core.$strip>;
//# sourceMappingURL=common.d.ts.map