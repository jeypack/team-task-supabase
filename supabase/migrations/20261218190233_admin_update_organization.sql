
create or replace function public.admin_update_organization(
  _org_id uuid,
  _name text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Nur Super-Admins dürfen Organisationen bearbeiten
  if not public.is_super_admin() then
    raise exception 'Permission denied: super_admin required.'
      using errcode = '42501';
  end if;

  -- Parameter prüfen
  if _org_id is null or _name is null or btrim(_name) = '' then
    raise exception 'Organization ID and name are required.'
      using errcode = '22023';
  end if;

  -- Organisationsnamen aktualisieren
  update public.organizations
  set name = btrim(_name)
  where id = _org_id;

  -- Prüfen, ob Organisation existiert
  if not found then
    raise exception 'Organization not found.'
      using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.admin_update_organization(uuid, text)
from public, anon;

grant execute on function public.admin_update_organization(uuid, text)
to authenticated;
