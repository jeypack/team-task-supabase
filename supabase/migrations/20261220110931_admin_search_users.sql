
create or replace function public.admin_search_users(_query text)
returns table (
  user_id uuid,
  user_email text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  search_term text := lower(btrim(_query));
begin
  if not coalesce(public.is_super_admin(), false) then
    raise exception 'Super-Admin-Berechtigung erforderlich.'
      using errcode = '42501';
  end if;

  if search_term is null or length(search_term) < 2 then
    raise exception 'Die Suche benötigt mindestens zwei Zeichen.'
      using errcode = '22023';
  end if;

  return query
  select
    u.id,
    u.email::text
  from auth.users u
  join public.profiles p
    on p.id = u.id
  where position(search_term in lower(u.email)) > 0
  order by u.email
  limit 10;
end;
$$;

revoke all on function public.admin_search_users(text)
from public, anon;

grant execute on function public.admin_search_users(text)
to authenticated;
