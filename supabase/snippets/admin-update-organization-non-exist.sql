begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '0f9a57b6-c0aa-4160-80b4-288f9aeb44ba',
  true
);

select public.admin_update_organization(
  '00000000-0000-0000-0000-000000000000',
  'Testorganisation',
  'active'::public.organization_status
);

rollback;