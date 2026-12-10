select
  u.id,
  u.email,
  u.email_confirmed_at,
  p.display_name,
  u.created_at
from auth.users u
left join public.profiles p
  on p.id = u.id
order by u.created_at;