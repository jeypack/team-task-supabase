insert into public.memberships (
  user_id,
  organization_id,
  role
)
values (
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  '36cef10f-ddd1-47f3-b81c-687020987771',
  'member'
)
returning *;