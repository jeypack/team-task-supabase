
create or replace function public.admin_find_user_by_email(_email text)
returns table (
  user_id uuid,
  user_email text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  -- Nur Super-Admins dürfen Benutzer suchen.
  if not coalesce(public.is_super_admin(), false) then
    raise exception 'Super-Admin-Berechtigung erforderlich.'
      using errcode = '42501';
  end if;

  if _email is null or btrim(_email) = '' then
    raise exception 'E-Mail-Adresse darf nicht leer sein.'
      using errcode = '22023';
  end if;

  return query
  select
    u.id,
    u.email::text
  from auth.users u
  join public.profiles p
    on p.id = u.id
  where lower(u.email) = lower(btrim(_email))
  limit 1;
end;
$$;

revoke all on function public.admin_find_user_by_email(text)
from public, anon;

grant execute on function public.admin_find_user_by_email(text)
to authenticated;
