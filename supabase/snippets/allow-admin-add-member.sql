begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  'a5df4b14-8868-472a-a6ed-043d42a353c8',
  true
);

select public.add_organization_member(
  '36cef10f-ddd1-47f3-b81c-687020987771',
  '9bd0e5b6-aa5e-4f75-886d-9e708d2e6790',
  'member'
);

rollback;