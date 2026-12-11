begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

select public.add_organization_member(
  '36cef10f-ddd1-47f3-b81c-687020987771',
  'a5df4b14-8868-472a-a6ed-043d42a353c8',
  'member'
);

rollback;