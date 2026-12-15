import { createClient, type SupabaseClient } from '@supabase/supabase-js';

const URL = Deno.env.get('SUPABASE_URL') ?? '';
const ANON = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
const SERVICE = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';

export function hasServerEnv(): boolean {
  return URL.length > 0 && ANON.length > 0;
}

export function hasServiceEnv(): boolean {
  return hasServerEnv() && SERVICE.length > 0;
}

/**
 * Caller-scoped client. RLS and the RESTRICTIVE aal2 policy apply, so
 * `my_permissions` returns nothing without a valid aal2 session.
 */
export function userClient(token: string): SupabaseClient {
  return createClient(URL, ANON, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

/**
 * Service client. NEVER forwards the caller's JWT — forwarding it would run
 * the Admin API under the caller's RLS and the invitation would fail.
 */
export function serviceClient(): SupabaseClient {
  return createClient(URL, SERVICE, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}
