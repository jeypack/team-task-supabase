select
  p.proname as function_name,
  pg_get_functiondef(p.oid) as definition
from pg_proc p
join pg_namespace n
  on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in (
    'is_org_member',
    'has_org_role',
    'is_project_member',
    'is_valid_task_assignee'
  )
order by p.proname;