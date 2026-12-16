import type { SupabaseClient } from '@supabase/supabase-js';
import { hasPermission } from './contracts.ts';

export interface Caller {
  readonly userId: string;
  readonly staffId: string;
  readonly permissions: readonly string[];
}

/**
 * Authorization is read through the caller-scoped `my_permissions` view
 * (security_invoker = true). No service key is used for the check, so a
 * missing aal2 claim yields an empty set and the call is refused.
 */
export async function resolveCaller(client: SupabaseClient): Promise<Caller | null> {
  const { data: authData, error: authError } = await client.auth.getUser();
  if (authError || !authData?.user) return null;
  const userId = authData.user.id;

  const { data: rows, error } = await client.from('my_permissions').select('permission_id');
  if (error || !rows) return null;

  const permissions = [...new Set(rows.map((r: { permission_id: string }) => r.permission_id))];
  if (permissions.length === 0) return null;

  const { data: assignments, error: assignError } = await client
    .from('my_role_assignments')
    .select('staff_id')
    .limit(1);
  if (assignError || !assignments || assignments.length === 0) return null;
  const first = assignments[0];
  if (!first) return null;
  return { userId, staffId: first.staff_id as string, permissions };
}

export function lacks(caller: Caller, permission: string): boolean {
  return !hasPermission(caller.permissions, permission);
}
