begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  true
);

select public.add_organization_member(
  '36cef10f-ddd1-47f3-b81c-687020987771',
  '9bd0e5b6-aa5e-4f75-886d-9e708d2e6790',
  'member'
);

rollback;