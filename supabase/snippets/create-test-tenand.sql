begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '0f9a57b6-c0aa-4160-80b4-288f9aeb44ba',
  true
);

select public.admin_create_organization(
  'Testkunde GmbH',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948'
);

commit;