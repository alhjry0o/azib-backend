// Server-side fixed-window rate limit. The counter lives in Postgres because
// Edge code must hold no mutable global state.
//
// FAIL-CLOSED: if the counter cannot be read, the caller is refused. An outage
// of the limiter must not silently disable the control.
import type { SupabaseClient } from '@supabase/supabase-js';

export interface RateDecision {
  readonly allowed: boolean;
  readonly hits: number;
  readonly limit: number;
  readonly resetAt: string;
}

/** Security defaults — NOT product policy. Overridable by env, declared in P19.1. */
export const RATE_WINDOW_SECONDS = 60;
export const RATE_PRE_LIMIT = 30;
export const RATE_POST_LIMIT = 20;

function envInt(name: string, fallback: number): number {
  const raw = Deno.env.get(name) ?? '';
  if (!/^[0-9]+$/.test(raw)) return fallback;
  const parsed = Number.parseInt(raw, 10);
  return parsed > 0 ? parsed : fallback;
}

export function rateWindowSeconds(): number {
  return envInt('AZIB_RL_WINDOW_SECONDS', RATE_WINDOW_SECONDS);
}
export function ratePreLimit(): number {
  return envInt('AZIB_RL_PRE_LIMIT', RATE_PRE_LIMIT);
}
export function ratePostLimit(): number {
  return envInt('AZIB_RL_POST_LIMIT', RATE_POST_LIMIT);
}

/** Returns null when the limiter itself failed — the caller MUST refuse. */
export async function consumeRateLimit(
  admin: SupabaseClient,
  key: string,
  limit: number,
  windowSeconds: number,
): Promise<RateDecision | null> {
  const { data, error } = await admin.rpc('consume_rate_limit', {
    p_key: key,
    p_limit: limit,
    p_window_seconds: windowSeconds,
  });
  if (error || data === null || typeof data !== 'object') return null;
  const row = data as Record<string, unknown>;
  return {
    allowed: row.allowed === true,
    hits: typeof row.hits === 'number' ? row.hits : 0,
    limit: typeof row.limit === 'number' ? row.limit : limit,
    resetAt: typeof row.resetAt === 'string' ? row.resetAt : '',
  };
}
