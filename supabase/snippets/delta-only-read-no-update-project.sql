begin;

set local role authenticated;

select set_config(
  'request.jwt.claim.sub',
  '3f882dd3-ea06-4c06-93c0-7f40907819b9',
  true
);

update public.projects
set description = 'Von Delta geändert'
where id = '9f3221d6-ff34-4285-9634-c8bf7ce8bd17'
returning *;

rollback;