create or replace function public.admin_update_organization(
  _org_id uuid,
  _name text,
  _status public.organization_status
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
  if _org_id is null
    or _name is null
    or pg_catalog.btrim(_name) = ''
    or _status is null
  then
    raise exception 'Organization ID, name and status are required.'
      using errcode = '22023';
  end if;

  -- Organisationsname prüfen
  if pg_catalog.length(pg_catalog.btrim(_name)) < 2
    or pg_catalog.length(pg_catalog.btrim(_name)) > 100
  then
    raise exception 'Organization name must contain 2 to 100 characters.'
      using errcode = '22023';
  end if;

  -- Organisation aktualisieren
  update public.organizations
  set
    name = pg_catalog.btrim(_name),
    status = _status
  where id = _org_id;

  -- Prüfen, ob Organisation existiert
  if not found then
    raise exception 'Organization not found.'
      using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.admin_update_organization(
  uuid,
  text,
  public.organization_status
) from public, anon;

grant execute on function public.admin_update_organization(
  uuid,
  text,
  public.organization_status
) to authenticated;