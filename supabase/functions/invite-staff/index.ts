// Staff accounts are created ONLY here. Two clients on purpose:
//   1. caller-scoped client -> authorize through my_permissions (RLS + aal2)
//   2. service client WITHOUT the caller's JWT -> Auth Admin API
// generateLink({type:'invite'}) creates the user, sends NO email, and returns
// properties.hashed_token, which is stored verbatim in token_hash.
// action_link / email_otp are credentials: returned once, never logged/stored.
// NON-ATOMIC (declared): Auth API + DB are two systems. On a DB failure we
// compensate with admin.deleteUser; a crash between them leaves an orphan user.
import { hasServiceEnv, serviceClient, userClient } from '../_shared/clients.ts';
import { resolveCaller, lacks } from '../_shared/authorize.ts';
import { InviteStaffInput } from '../_shared/schemas.ts';
import { bearer, fail, json, methodNotAllowed } from '../_shared/http.ts';

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') return methodNotAllowed();
  if (!hasServiceEnv()) return fail('SERVER_NOT_CONFIGURED', 503);

  const token = bearer(req);
  if (!token) return fail('NO_SESSION', 401);

  const caller = await resolveCaller(userClient(token));
  if (!caller) return fail('FORBIDDEN', 403);
  if (lacks(caller, 'auth.account.update') || lacks(caller, 'rbac.role.assign')) {
    return fail('FORBIDDEN', 403);
  }

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return fail('INVALID_JSON', 400);
  }
  const parsed = InviteStaffInput.safeParse(body);
  if (!parsed.success) return fail('VALIDATION_FAILED', 400);
  const input = parsed.data;

  const admin = serviceClient();

  // Declared duplicate check BEFORE creating anything (partial unique index
  // on email where status='pending' is the real guard against a race).
  const { data: pending, error: pendingError } = await admin
    .from('staff_invitations')
    .select('id')
    .eq('email', input.email)
    .eq('status', 'pending')
    .limit(1);
  if (pendingError) return fail('INVITATION_LOOKUP_FAILED', 500);
  if (pending && pending.length > 0) return fail('INVITATION_ALREADY_PENDING', 409);

  const link = await admin.auth.admin.generateLink({
    type: 'invite',
    email: input.email,
    options: { data: { display_name: input.displayName } },
  });
  if (link.error || !link.data?.properties?.hashed_token || !link.data.user) {
    return fail('INVITE_LINK_FAILED', 502);
  }
  const props = link.data.properties;
  const createdUserId = link.data.user.id;

  const compensate = async (): Promise<void> => {
    await admin.auth.admin.deleteUser(createdUserId);
  };

  const { data: staff, error: staffError } = await admin
    .from('staff_profiles')
    .insert({
      user_id: createdUserId,
      display_name: input.displayName,
      status: 'invited',
      data_origin: 'real',
    })
    .select('id')
    .single();
  if (staffError || !staff) {
    await compensate();
    return fail('STAFF_PROFILE_FAILED', 500);
  }

  // expires_at is stamped by the server-policy trigger (7 days, changeable).
  const { data: invitation, error: inviteError } = await admin
    .from('staff_invitations')
    .insert({
      email: input.email,
      invited_by: caller.staffId,
      role_id: input.roleId,
      regions: input.regions ?? [],
      token_hash: props.hashed_token,
      expires_at: new Date().toISOString(),
    })
    .select('id, email, role_id, status, expires_at')
    .single();
  if (inviteError || !invitation) {
    await admin.from('staff_profiles').delete().eq('id', staff.id);
    await compensate();
    if ((inviteError as { code?: string } | null)?.code === '23505') {
      return fail('INVITATION_ALREADY_PENDING', 409);
    }
    return fail('INVITATION_INSERT_FAILED', 500);
  }

  await admin.from('audit_logs').insert({
    actor_id: caller.staffId,
    actor_kind: 'staff',
    action: 'staff.invitation.created',
    target: `staff_invitation:${invitation.id}`,
    meta: { role_id: input.roleId, reason_key: input.reasonKey },
    data_origin: 'real',
  });

  // Returned ONCE to the authorized caller. Never persisted, never logged.
  return json({
    ok: true,
    invitation,
    staffId: staff.id,
    actionLink: props.action_link,
    emailOtp: props.email_otp,
  }, 201);
});
