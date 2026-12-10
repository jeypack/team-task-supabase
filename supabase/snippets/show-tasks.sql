select
  t.id,
  t.title,
  t.completed,
  t.assigned_to,
  p.name as project_name,
  o.name as organization_name
from public.tasks t
join public.projects p
  on p.id = t.project_id
join public.organizations o
  on o.id = p.organization_id
order by t.created_at;