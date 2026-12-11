begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  true
);

select public.add_organization_member(
  '2e0ff698-d588-47d5-a4ca-970d80dc2bfd',
  '9bd0e5b6-aa5e-4f75-886d-9e708d2e6790',
  'member'
);

rollback;