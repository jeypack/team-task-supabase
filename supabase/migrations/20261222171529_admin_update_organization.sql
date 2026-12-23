create or replace function public.admin_update_organization(
  _org_id uuid,
  _name text,
  _status text
)
returns void
language plpgsql
security definer
set search_path = public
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
    or btrim(_name) = ''
    or _status is null
  then
    raise exception 'Organization ID, name and status are required.'
      using errcode = '22023';
  end if;

  -- Erlaubte Statuswerte prüfen
  if _status not in ('active', 'suspended', 'archived') then
    raise exception 'Invalid organization status.'
      using errcode = '22023';
  end if;

  -- Organisation aktualisieren
  update public.organizations
  set
    name = btrim(_name),
    status = _status
  where id = _org_id;

  -- Existenz prüfen
  if not found then
    raise exception 'Organization not found.'
      using errcode = 'P0002';
  end if;
end;
$$;

-- Ausführung nur für angemeldete Benutzer
revoke all on function public.admin_update_organization(uuid, text, text)
from public, anon;

grant execute on function public.admin_update_organization(uuid, text, text)
to authenticated;