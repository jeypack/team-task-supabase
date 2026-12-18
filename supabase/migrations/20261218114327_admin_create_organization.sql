
create or replace function public.admin_create_organization(
  _name text,
  _owner_user_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  _organization_id uuid;
begin
  -- Aufrufer muss Super-Admin sein
  if not public.is_super_admin() then
    raise exception 'Permission denied: super_admin required.'
      using errcode = '42501';
  end if;

  -- Organisationsname prüfen
  if _name is null or btrim(_name) = '' then
    raise exception 'Organization name must not be empty.'
      using errcode = '22023';
  end if;

  -- Owner muss bereits als Benutzer existieren
  if not exists (
    select 1
    from public.profiles
    where id = _owner_user_id
  ) then
    raise exception 'Owner user does not exist.'
      using errcode = '22023';
  end if;

  -- Organisation anlegen
  insert into public.organizations (name)
  values (btrim(_name))
  returning id into _organization_id;

  -- Initialen Owner zuweisen
  insert into public.memberships (
    organization_id,
    user_id,
    role
  )
  values (
    _organization_id,
    _owner_user_id,
    'owner'
  );

  return _organization_id;
end;
$$;

revoke all on function public.admin_create_organization(text, uuid)
from public, anon;

grant execute on function public.admin_create_organization(text, uuid)
to authenticated;
