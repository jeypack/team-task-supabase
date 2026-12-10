begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  true
);

update public.tasks
set assigned_to = 'a5df4b14-8868-472a-a6ed-043d42a353c8'
where id = '9085970f-d8d8-4616-9d57-34117a21449c'
returning *;

rollback;