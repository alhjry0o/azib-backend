create extension if not exists pgtap with schema extensions;
begin;
select plan(7);

select tests.make_user() as applicant \gset
select tests.make_program() as program \gset

select tests.as_user(:'applicant', 'aal1');

select isnt_empty(
  format($f$
    select public.submit_application(
      %L::uuid, 100000::bigint, 'note',
      '{"declarations":{"publicationConsent":true}}'::jsonb,
      '[{"kind":"identity","file_id":"f1","file_name":"id.pdf","mime_type":"application/pdf","size_bytes":1000,"sha256":"%s"}]'::jsonb,
      '{"ruleVersion":"eligibility-v1","gatePassed":true,"gates":[],"breakdown":[],"totalScore":70,"bandId":"partial","flags":[]}'::jsonb,
      '[{"kind":"identity","fingerprint":"%s"}]'::jsonb,
      'draft-1'
    ) $f$,
    :'program', repeat('a', 64), repeat('b', 64)),
  'an authenticated applicant can submit atomically'
);

select is(
  (select count(*)::int from public.assistance_applications
    where applicant_id = :'applicant' and status = 'submitted'),
  1, 'the application is submitted, not draft'
);
select ok(
  (select reference_number like 'AZIB-%' from public.assistance_applications
    where applicant_id = :'applicant'),
  'the reference is server-minted, never AZIB-DEMO-'
);
select is(
  (select count(*)::int from public.application_documents d
     join public.assistance_applications a on a.id = d.application_id
    where a.applicant_id = :'applicant'),
  1, 'the document was written in the same transaction'
);

-- The advisory table is GRANT-DENIED to authenticated (0023), so Postgres
-- raises 42501 BEFORE any policy runs. A count/is_empty assertion is the wrong
-- mechanism here (ADR-0009). The DENIAL is proven with throws_ok, and the
-- WRITE is proven separately below under a role that holds the grant.
-- Do NOT grant SELECT to authenticated: that would break scoreVisibility.
select throws_ok(
$$ select * from public.eligibility_assessments $$,
'42501', null,
'the applicant holds no grant on the advisory evaluation'
);
select throws_ok(
format($f$ select public.submit_application(%L::uuid, 999999999::bigint, null,
'{"declarations":{}}'::jsonb, '[]'::jsonb, null, '[]'::jsonb, 'draft-1') $f$, :'program'),
'22023', 'AMOUNT_OUT_OF_RANGE',
'an amount outside the program window is refused'
);
select tests.as_superuser();
-- Written in the SAME transaction by the SECURITY DEFINER RPC.
select is(
(select count(*)::int from public.eligibility_assessments e
join public.assistance_applications a on a.id = e.application_id
where a.applicant_id = :'applicant'),
1, 'the advisory assessment was written in the same transaction'
);
select * from finish();
rollback;
