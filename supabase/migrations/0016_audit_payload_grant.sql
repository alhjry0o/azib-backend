-- AD09.3 fix — 0015 revoked audit_chain_payload from PUBLIC but granted it to
-- nobody. public.verify_audit_chain() is SECURITY INVOKER, so `authenticated`
-- must hold EXECUTE on the shared canonical-payload helper.
-- The helper is pure (no IO, no table access) so this grants no data reach.
grant execute on function private.audit_chain_payload(public.audit_logs)
  to authenticated, service_role;
