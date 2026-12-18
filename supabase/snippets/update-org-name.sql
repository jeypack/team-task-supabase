begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '0f9a57b6-c0aa-4160-80b4-288f9aeb44ba',
  true
);

select public.admin_update_organization(
  '99b43aa4-d9f6-4ab7-b929-b19119366fad',
  'Testkunde GmbH'
);

select id, name, status
from public.organizations
where id = '99b43aa4-d9f6-4ab7-b929-b19119366fad';

commit;