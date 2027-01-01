


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE SCHEMA IF NOT EXISTS "public";


ALTER SCHEMA "public" OWNER TO "pg_database_owner";


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE TYPE "public"."organization_role" AS ENUM (
    'owner',
    'admin',
    'member'
);


ALTER TYPE "public"."organization_role" OWNER TO "postgres";


CREATE TYPE "public"."organization_status" AS ENUM (
    'active',
    'suspended',
    'archived'
);


ALTER TYPE "public"."organization_status" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."add_organization_member"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role" DEFAULT 'member'::"public"."organization_role") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
declare
  _membership_id uuid;
begin
  -- Check caller permissions
  if not public.has_org_role(
    _org_id,
    array['owner', 'admin']
  ) then
    raise exception 'Insufficient permissions'
      using errcode = '42501';
  end if;

  -- Owner role cannot be assigned here
  if _role = 'owner' then
    raise exception 'Owner role cannot be assigned with this function';
  end if;

  -- Only owners can add admins
  if _role = 'admin'
     and not public.has_org_role(_org_id, array['owner']) then
    raise exception 'Only owners can add admins'
      using errcode = '42501';
  end if;

  -- Check whether user exists
  if not exists (
    select 1
    from public.profiles
    where id = _user_id
  ) then
    raise exception 'User does not exist'
      using errcode = 'P0002';
  end if;

  -- Check for existing membership
  if exists (
    select 1
    from public.memberships
    where organization_id = _org_id
      and user_id = _user_id
  ) then
    raise exception 'User is already a member'
      using errcode = '23505';
  end if;

  insert into public.memberships (
    organization_id,
    user_id,
    role
  )
  values (
    _org_id,
    _user_id,
    _role
  )
  returning id into _membership_id;

  return _membership_id;
end;
$$;


ALTER FUNCTION "public"."add_organization_member"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_create_organization"("_name" "text", "_owner_user_id" "uuid") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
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


ALTER FUNCTION "public"."admin_create_organization"("_name" "text", "_owner_user_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_find_user_by_email"("_email" "text") RETURNS TABLE("user_id" "uuid", "user_email" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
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


ALTER FUNCTION "public"."admin_find_user_by_email"("_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_list_organizations"() RETURNS TABLE("organization_id" "uuid", "organization_name" "text", "organization_status" "public"."organization_status", "created_at" timestamp with time zone, "owner_user_id" "uuid", "owner_display_name" "text", "owner_email" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
begin
  -- Nur Super-Admins dürfen die Kundenübersicht abrufen
  if not public.is_super_admin() then
    raise exception 'Permission denied: super_admin required.'
      using errcode = '42501';
  end if;

  return query
    select
      o.id,
      o.name,
      o.status,
      o.created_at,
      p.id,
      p.display_name,
      u.email::text
    from public.organizations o
    left join public.memberships m
      on m.organization_id = o.id
      and m.role = 'owner'
    left join public.profiles p
      on p.id = m.user_id
    left join auth.users u
      on u.id = p.id
    order by o.created_at desc;
end;
$$;


ALTER FUNCTION "public"."admin_list_organizations"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_search_users"("_query" "text") RETURNS TABLE("user_id" "uuid", "user_email" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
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


ALTER FUNCTION "public"."admin_search_users"("_query" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."admin_update_organization"("_org_id" "uuid", "_name" "text", "_status" "public"."organization_status") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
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


ALTER FUNCTION "public"."admin_update_organization"("_org_id" "uuid", "_name" "text", "_status" "public"."organization_status") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."create_organization"("_name" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
declare
  _user_id uuid;
  _org_id uuid;
begin
  _user_id := auth.uid();

  if _user_id is null then
    raise exception 'Authentication required';
  end if;

  if _name is null or length(trim(_name)) = 0 then
    raise exception 'Organization name is required';
  end if;

  insert into public.organizations (name)
  values (trim(_name))
  returning id into _org_id;

  insert into public.memberships (
    user_id,
    organization_id,
    role
  )
  values (
    _user_id,
    _org_id,
    'owner'
  );

  return _org_id;
end;
$$;


ALTER FUNCTION "public"."create_organization"("_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."handle_new_user"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
begin
  insert into public.profiles (id)
  values (new.id);

  return new;
end;
$$;


ALTER FUNCTION "public"."handle_new_user"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."has_org_role"("_org_id" "uuid", "_roles" "text"[]) RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
  select exists (
    select 1
    from public.memberships m
    join public.organizations o
      on o.id = m.organization_id
    where m.organization_id = _org_id
      and m.user_id = (select auth.uid())
      and m.role::text = any(_roles)
      and o.status = 'active'
  );
$$;


ALTER FUNCTION "public"."has_org_role"("_org_id" "uuid", "_roles" "text"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_org_member"("_org_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
  select exists (
    select 1
    from public.memberships m
    join public.organizations o
      on o.id = m.organization_id
    where m.organization_id = _org_id
      and m.user_id = (select auth.uid())
      and o.status = 'active'
  );
$$;


ALTER FUNCTION "public"."is_org_member"("_org_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_project_member"("_project_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
  select exists (
    select 1
    from public.projects p
    join public.organizations o
      on o.id = p.organization_id
    join public.memberships m
      on m.organization_id = p.organization_id
    where p.id = _project_id
      and m.user_id = (select auth.uid())
      and o.status = 'active'
  );
$$;


ALTER FUNCTION "public"."is_project_member"("_project_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_super_admin"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
  select exists (
    select 1
    from public.system_roles sr
    where sr.user_id = (select auth.uid())
      and sr.role = 'super_admin'
  );
$$;


ALTER FUNCTION "public"."is_super_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_valid_task_assignee"("_project_id" "uuid", "_assigned_to" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
  select
    _assigned_to is null
    or exists (
      select 1
      from public.projects p
      join public.organizations o
        on o.id = p.organization_id
      join public.memberships m
        on m.organization_id = p.organization_id
      where p.id = _project_id
        and m.user_id = _assigned_to
        and o.status = 'active'
    );
$$;


ALTER FUNCTION "public"."is_valid_task_assignee"("_project_id" "uuid", "_assigned_to" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."remove_organization_member"("_org_id" "uuid", "_user_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
declare
  _target_role public.organization_role;
begin
  -- Check caller permissions
  if not public.has_org_role(
    _org_id,
    array['owner', 'admin']
  ) then
    raise exception 'Insufficient permissions'
      using errcode = '42501';
  end if;

  -- Lock and read target membership
  select role
  into _target_role
  from public.memberships
  where organization_id = _org_id
    and user_id = _user_id
  for update;

  if not found then
    raise exception 'Membership not found'
      using errcode = 'P0002';
  end if;

  -- Owner cannot be removed
  if _target_role = 'owner' then
    raise exception 'Owner cannot be removed';
  end if;

  -- Admins cannot remove other admins
  if _target_role = 'admin'
     and not public.has_org_role(_org_id, array['owner']) then
    raise exception 'Only owners can remove admins'
      using errcode = '42501';
  end if;

  delete from public.memberships
  where organization_id = _org_id
    and user_id = _user_id;
end;
$$;


ALTER FUNCTION "public"."remove_organization_member"("_org_id" "uuid", "_user_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_member_role"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
begin
  -- Only owners can change roles
  if not public.has_org_role(_org_id, array['owner']) then
    raise exception 'Only owners can change member roles'
      using errcode = '42501';
  end if;

  -- Owner role cannot be assigned
  if _role = 'owner' then
    raise exception 'Owner role cannot be assigned with this function';
  end if;

  update public.memberships
  set role = _role
  where organization_id = _org_id
    and user_id = _user_id
    and role <> 'owner';

  if not found then
    raise exception 'Membership not found or is owner'
      using errcode = 'P0002';
  end if;
end;
$$;


ALTER FUNCTION "public"."update_member_role"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."memberships" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "organization_id" "uuid" NOT NULL,
    "role" "public"."organization_role" DEFAULT 'member'::"public"."organization_role" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."memberships" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."organizations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "status" "public"."organization_status" DEFAULT 'active'::"public"."organization_status" NOT NULL
);


ALTER TABLE "public"."organizations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" NOT NULL,
    "display_name" "text",
    "avatar_url" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."projects" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "organization_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."projects" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."system_roles" (
    "user_id" "uuid" NOT NULL,
    "role" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "system_roles_role_check" CHECK (("role" = 'super_admin'::"text"))
);


ALTER TABLE "public"."system_roles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."tasks" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "project_id" "uuid" NOT NULL,
    "title" "text" NOT NULL,
    "description" "text",
    "completed" boolean DEFAULT false NOT NULL,
    "assigned_to" "uuid",
    "due_date" "date",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."tasks" OWNER TO "postgres";


ALTER TABLE ONLY "public"."memberships"
    ADD CONSTRAINT "memberships_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."memberships"
    ADD CONSTRAINT "memberships_user_id_organization_id_key" UNIQUE ("user_id", "organization_id");



ALTER TABLE ONLY "public"."organizations"
    ADD CONSTRAINT "organizations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."projects"
    ADD CONSTRAINT "projects_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."system_roles"
    ADD CONSTRAINT "system_roles_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."tasks"
    ADD CONSTRAINT "tasks_pkey" PRIMARY KEY ("id");



CREATE INDEX "memberships_organization_id_idx" ON "public"."memberships" USING "btree" ("organization_id");



CREATE INDEX "memberships_user_id_idx" ON "public"."memberships" USING "btree" ("user_id");



CREATE INDEX "projects_organization_id_idx" ON "public"."projects" USING "btree" ("organization_id");



CREATE INDEX "tasks_assigned_to_idx" ON "public"."tasks" USING "btree" ("assigned_to");



CREATE INDEX "tasks_project_id_idx" ON "public"."tasks" USING "btree" ("project_id");



ALTER TABLE ONLY "public"."memberships"
    ADD CONSTRAINT "memberships_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."memberships"
    ADD CONSTRAINT "memberships_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY ("id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."projects"
    ADD CONSTRAINT "projects_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "public"."organizations"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."system_roles"
    ADD CONSTRAINT "system_roles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."tasks"
    ADD CONSTRAINT "tasks_assigned_to_fkey" FOREIGN KEY ("assigned_to") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."tasks"
    ADD CONSTRAINT "tasks_project_id_fkey" FOREIGN KEY ("project_id") REFERENCES "public"."projects"("id") ON DELETE CASCADE;



CREATE POLICY "Members can create projects" ON "public"."projects" FOR INSERT TO "authenticated" WITH CHECK ("public"."is_org_member"("organization_id"));



CREATE POLICY "Members can create tasks" ON "public"."tasks" FOR INSERT TO "authenticated" WITH CHECK (("public"."is_project_member"("project_id") AND "public"."is_valid_task_assignee"("project_id", "assigned_to")));



CREATE POLICY "Members can update tasks" ON "public"."tasks" FOR UPDATE TO "authenticated" USING ("public"."is_project_member"("project_id")) WITH CHECK (("public"."is_project_member"("project_id") AND "public"."is_valid_task_assignee"("project_id", "assigned_to")));



CREATE POLICY "Members can view memberships" ON "public"."memberships" FOR SELECT TO "authenticated" USING ("public"."is_org_member"("organization_id"));



CREATE POLICY "Members can view organizations" ON "public"."organizations" FOR SELECT TO "authenticated" USING ("public"."is_org_member"("id"));



CREATE POLICY "Members can view projects" ON "public"."projects" FOR SELECT TO "authenticated" USING ("public"."is_org_member"("organization_id"));



CREATE POLICY "Members can view tasks" ON "public"."tasks" FOR SELECT TO "authenticated" USING ("public"."is_project_member"("project_id"));



CREATE POLICY "Owners and admins can delete projects" ON "public"."projects" FOR DELETE TO "authenticated" USING ("public"."has_org_role"("organization_id", ARRAY['owner'::"text", 'admin'::"text"]));



CREATE POLICY "Owners and admins can delete tasks" ON "public"."tasks" FOR DELETE TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."projects" "p"
  WHERE (("p"."id" = "tasks"."project_id") AND "public"."has_org_role"("p"."organization_id", ARRAY['owner'::"text", 'admin'::"text"])))));



CREATE POLICY "Owners and admins can update organizations" ON "public"."organizations" FOR UPDATE TO "authenticated" USING ("public"."has_org_role"("id", ARRAY['owner'::"text", 'admin'::"text"])) WITH CHECK ("public"."has_org_role"("id", ARRAY['owner'::"text", 'admin'::"text"]));



CREATE POLICY "Owners and admins can update projects" ON "public"."projects" FOR UPDATE TO "authenticated" USING ("public"."has_org_role"("organization_id", ARRAY['owner'::"text", 'admin'::"text"])) WITH CHECK ("public"."has_org_role"("organization_id", ARRAY['owner'::"text", 'admin'::"text"]));



CREATE POLICY "Super admins can read all organizations" ON "public"."organizations" FOR SELECT TO "authenticated" USING (( SELECT "public"."is_super_admin"() AS "is_super_admin"));



CREATE POLICY "Users can read their own system role" ON "public"."system_roles" FOR SELECT TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "Users can update own profile" ON "public"."profiles" FOR UPDATE TO "authenticated" USING (("id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "Users can view own profile" ON "public"."profiles" FOR SELECT TO "authenticated" USING (("id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."memberships" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."organizations" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."projects" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."system_roles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."tasks" ENABLE ROW LEVEL SECURITY;


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



REVOKE ALL ON FUNCTION "public"."add_organization_member"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."add_organization_member"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") TO "authenticated";
GRANT ALL ON FUNCTION "public"."add_organization_member"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_create_organization"("_name" "text", "_owner_user_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_create_organization"("_name" "text", "_owner_user_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_create_organization"("_name" "text", "_owner_user_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_find_user_by_email"("_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_find_user_by_email"("_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_find_user_by_email"("_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_list_organizations"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_list_organizations"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_list_organizations"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_search_users"("_query" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_search_users"("_query" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_search_users"("_query" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."admin_update_organization"("_org_id" "uuid", "_name" "text", "_status" "public"."organization_status") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."admin_update_organization"("_org_id" "uuid", "_name" "text", "_status" "public"."organization_status") TO "authenticated";
GRANT ALL ON FUNCTION "public"."admin_update_organization"("_org_id" "uuid", "_name" "text", "_status" "public"."organization_status") TO "service_role";



REVOKE ALL ON FUNCTION "public"."create_organization"("_name" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."create_organization"("_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."create_organization"("_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "anon";
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."has_org_role"("_org_id" "uuid", "_roles" "text"[]) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."has_org_role"("_org_id" "uuid", "_roles" "text"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."has_org_role"("_org_id" "uuid", "_roles" "text"[]) TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_org_member"("_org_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_org_member"("_org_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_org_member"("_org_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_project_member"("_project_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_project_member"("_project_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_project_member"("_project_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_super_admin"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_super_admin"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_super_admin"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_valid_task_assignee"("_project_id" "uuid", "_assigned_to" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_valid_task_assignee"("_project_id" "uuid", "_assigned_to" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_valid_task_assignee"("_project_id" "uuid", "_assigned_to" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."remove_organization_member"("_org_id" "uuid", "_user_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."remove_organization_member"("_org_id" "uuid", "_user_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."remove_organization_member"("_org_id" "uuid", "_user_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."update_member_role"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."update_member_role"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_member_role"("_org_id" "uuid", "_user_id" "uuid", "_role" "public"."organization_role") TO "service_role";



GRANT ALL ON TABLE "public"."memberships" TO "anon";
GRANT ALL ON TABLE "public"."memberships" TO "authenticated";
GRANT ALL ON TABLE "public"."memberships" TO "service_role";



GRANT ALL ON TABLE "public"."organizations" TO "anon";
GRANT ALL ON TABLE "public"."organizations" TO "authenticated";
GRANT ALL ON TABLE "public"."organizations" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "anon";
GRANT ALL ON TABLE "public"."profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."profiles" TO "service_role";



GRANT ALL ON TABLE "public"."projects" TO "anon";
GRANT ALL ON TABLE "public"."projects" TO "authenticated";
GRANT ALL ON TABLE "public"."projects" TO "service_role";



GRANT ALL ON TABLE "public"."system_roles" TO "anon";
GRANT ALL ON TABLE "public"."system_roles" TO "authenticated";
GRANT ALL ON TABLE "public"."system_roles" TO "service_role";



GRANT ALL ON TABLE "public"."tasks" TO "anon";
GRANT ALL ON TABLE "public"."tasks" TO "authenticated";
GRANT ALL ON TABLE "public"."tasks" TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";







