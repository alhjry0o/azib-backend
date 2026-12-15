// Role grants run under the CALLER's client so RLS, the RESTRICTIVE aal2
// policy and every SoD trigger apply. SoD is additionally evaluated from the
// vendored rules before the write, so the refusal carries a declared code.
// There is NO bypass: not for super_admin, not for an elevated session.
import { hasServerEnv, userClient } from '../_shared/clients.ts';
import { lacks, resolveCaller } from '../_shared/authorize.ts';
import { AssignRoleInput } from '../_shared/schemas.ts';
import { evaluateSod } from '../_shared/contracts.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServerEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);

  const client = userClient(token);
  const caller = await resolveCaller(client);
  if (!caller) return fail('FORBIDDEN', 403);
  if (lacks(caller, 'rbac.role.assign')) return fail('FORBIDDEN', 403);

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return fail('INVALID_JSON', 400);
  }
  const parsed = AssignRoleInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;

  const violations = evaluateSod({
    action: 'role.grant',
    actorId: caller.staffId,
    actorRoles: [],
    subjectId: input.staffId,
    secondApproverId: input.secondApproverId ?? null,
    targetRole: input.roleId,
    // No relations source exists yet (declared open item), so related-party
    // COI cannot be evaluated here. Self-COI and two-person ARE enforced.
    relatedPartyIds: [],
  });
  if (violations.length > 0) {
    return fail(violations[0]?.code ?? 'SOD_VIOLATION', 409);
  }

  const { data, error } = await client
    .from('staff_role_assignments')
    .insert({
      staff_id: input.staffId,
      role_id: input.roleId,
      regions: input.regions ?? [],
      starts_at: input.startsAt ?? new Date().toISOString(),
      ends_at: input.endsAt ?? null,
      granted_by: caller.staffId,
      second_approver_id: input.secondApproverId ?? null,
      reason_key: input.reasonKey,
    })
    .select('id, staff_id, role_id, regions, starts_at, ends_at')
    .single();

  if (error || !data) {
    const code = (error as { code?: string; message?: string } | null);
    if (code?.code === '23505') return fail('ASSIGNMENT_CONFLICT', 409);
    if (code?.message?.includes('SELF_GRANT_FORBIDDEN')) return fail('COI_SELF', 409);
    if (code?.message?.includes('TWO_PERSON_REQUIRED')) return fail('TWO_PERSON_REQUIRED', 409);
    if (code?.message?.includes('AUDITOR_ROLE_CONFLICT')) return fail('AUDITOR_ROLE_CONFLICT', 409);
    return fail('ASSIGNMENT_FAILED', 403);
  }

  await client.from('audit_logs').insert({
    actor_id: caller.staffId,
    actor_kind: 'staff',
    action: 'staff.role.assigned',
    target: `staff_role_assignment:${data.id}`,
    meta: { role_id: input.roleId, reason_key: input.reasonKey },
    data_origin: 'real',
  });

  return json({ ok: true, assignment: data }, 201);
});
