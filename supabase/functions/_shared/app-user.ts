import type { SupabaseClient } from '@supabase/supabase-js';

export interface AppUser {
  readonly userId: string;
}

/**
 * Mobile users hold aal1 and have NO staff permissions, so `resolveCaller`
 * (which reads my_permissions) must NOT be used for them. Identity here is
 * the verified GoTrue user; authorization is enforced inside each SQL RPC.
 */
export async function resolveAppUser(client: SupabaseClient): Promise<AppUser | null> {
  const { data, error } = await client.auth.getUser();
  if (error || !data?.user) return null;
  return { userId: data.user.id };
}
