begin;
set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-ccdeddc68948',
  true
);

select id, name, status
from public.organizations
where id = '99b43aa4-d9f6-4ab7-b929-b19119366fad';

select public.is_org_member(
  '99b43aa4-d9f6-4ab7-b929-b19119366fad'
);

rollback;