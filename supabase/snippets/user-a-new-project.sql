begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '67df98a2-4d37-4a78-82b4-cd9eddc68948',
  true
);

insert into public.projects (
  organization_id,
  name,
  description
)
values (
  '36cef10f-ddd1-47f3-b81c-687020987771',
  'Website Relaunch',
  'Neuer Webauftritt für Team Alpha'
)
returning *;

commit;