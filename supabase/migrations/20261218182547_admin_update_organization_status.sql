
create or replace function public.admin_update_organization_status(
  _org_id uuid,
  _status public.organization_status
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Nur Super-Admins dürfen Status ändern
  if not public.is_super_admin() then
    raise exception 'Permission denied: super_admin required.'
      using errcode = '42501';
  end if;

  -- Parameter prüfen
  if _org_id is null or _status is null then
    raise exception 'Organization ID and status are required.'
      using errcode = '22023';
  end if;

  -- Status aktualisieren
  update public.organizations
  set status = _status
  where id = _org_id;

  -- Prüfen, ob Organisation existiert
  if not found then
    raise exception 'Organization not found.'
      using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.admin_update_organization_status(
  uuid,
  public.organization_status
) from public, anon;

grant execute on function public.admin_update_organization_status(
  uuid,
  public.organization_status
) to authenticated;
