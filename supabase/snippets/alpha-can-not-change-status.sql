begin;
set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

select public.admin_update_organization_status(
  '99b43aa4-d9f6-4ab7-b929-b19119366fad',
  'active'
);

rollback;