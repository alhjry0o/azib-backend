import { z } from 'zod';
import { ADMIN_ROLES, isReasonKey } from './contracts.ts';

const ReasonKey = z.string().refine((v) => isReasonKey(v), { message: 'REASON_KEY_INVALID' });
const RoleId = z.enum(ADMIN_ROLES as unknown as [string, ...string[]]);
const Regions = z.array(z.string().min(1).max(64)).max(30);

export const InviteStaffInput = z.object({
  email: z.string().trim().email().max(254),
  displayName: z.string().trim().min(2).max(120),
  roleId: RoleId,
  regions: Regions.optional(),
  reasonKey: ReasonKey,
});

export const AssignRoleInput = z.object({
  staffId: z.string().uuid(),
  roleId: RoleId,
  regions: Regions.optional(),
  startsAt: z.string().datetime().optional(),
  endsAt: z.string().datetime().nullable().optional(),
  secondApproverId: z.string().uuid().nullable().optional(),
  reasonKey: ReasonKey,
});

export const VerifyChainInput = z.object({}).strict();

export const ChainReport = z.object({
  ok: z.boolean(),
  length: z.number().int().nonnegative(),
  headHash: z.string().length(64),
  brokenAtSeq: z.number().int().nullable(),
});

export type InviteStaffInput = z.infer<typeof InviteStaffInput>;
export type AssignRoleInput = z.infer<typeof AssignRoleInput>;
