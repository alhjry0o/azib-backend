create extension if not exists pgtap with schema extensions;
begin;
select plan(2);

select tests.bootstrap_admin() as admin \gset
select tests.make_staff('Writable Target') as target \gset
select tests.make_staff('Approver') as approver \gset
select tests.as_staff(tests.user_of(:'admin'), 'aal2');

-- A permitted write is proven with RETURNING, never with lives_ok (which
-- would also pass on zero rows).
select isnt_empty(
  format($f$
    insert into public.staff_role_assignments
      (staff_id, role_id, granted_by, second_approver_id, reason_key)
    values (%L, 'customer_support', %L, %L, 'admin:reasons.test')
    returning id
  $f$, :'target', :'admin', :'approver'),
  'a permitted role grant actually inserts a row'
);

select isnt_empty(
  $$ insert into public.audit_logs (actor_kind, action, target, data_origin)
     values ('staff','test.append','test:append','demo') returning seq $$,
  'a permitted audit append actually inserts a row'
);

select tests.as_superuser();
select * from finish();
rollback;
