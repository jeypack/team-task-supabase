"use server";

import {revalidatePath} from "next/cache";
import {redirect} from "next/navigation";
import {z} from "zod";
import {createClient} from "@/lib/supabase/server";

const createOrganizationSchema = z.object({
  name: z
    .string()
    .trim()
    .min(2, "Der Organisationsname muss mindestens 2 Zeichen haben.")
    .max(100, "Der Organisationsname darf maximal 100 Zeichen haben."),
  ownerUserId: z.uuid("Bitte einen gültigen Owner auswählen."),
});

const updateOrganizationSchema = z.object({
  organizationId: z.uuid("Ungültige Organisations-ID."),
  name: z
    .string()
    .trim()
    .min(2, "Der Organisationsname muss mindestens 2 Zeichen haben.")
    .max(100, "Der Organisationsname darf maximal 100 Zeichen haben."),
  status: z.enum(["active", "suspended", "archived"], {
    error: "Bitte einen gültigen Status auswählen.",
  }),
});

export type OwnerOption = {
  user_id: string;
  user_email: string;
};

export type SearchUsersResult = {
  users: OwnerOption[];
  error?: string;
};

export type CreateOrganizationState = {
  error?: string;
  success?: string;
};

export type UpdateOrganizationState = {
  error?: string;
  success?: string;
};

// Benutzer für die Owner-Combobox suchen
export async function searchUsersAction(
  query: string,
): Promise<SearchUsersResult> {
  const searchTerm = query.trim();

  if (searchTerm.length < 2) {
    return {users: []};
  }

  const supabase = await createClient();

  const {data, error} = await supabase.rpc("admin_search_users", {
    _query: searchTerm,
  });

  if (error) {
    return {
      users: [],
      error: "Die Benutzersuche ist fehlgeschlagen.",
    };
  }

  return {
    users: data ?? [],
  };
}

// Organisation mit ausgewähltem Owner anlegen
export async function createOrganizationAction(
  _prevState: CreateOrganizationState,
  formData: FormData,
): Promise<CreateOrganizationState> {
  const result = createOrganizationSchema.safeParse({
    name: formData.get("name"),
    ownerUserId: formData.get("ownerUserId"),
  });

  if (!result.success) {
    return {error: result.error.issues[0].message};
  }

  const {name, ownerUserId} = result.data;
  const supabase = await createClient();

  const {error} = await supabase.rpc("admin_create_organization", {
    _name: name,
    _owner_user_id: ownerUserId,
  });

  if (error) {
    return {
      error: "Die Organisation konnte nicht angelegt werden.",
    };
  }

  revalidatePath("/admin");

  return {
    success: `Die Organisation "${name}" wurde erfolgreich angelegt.`,
  };
}

// Organisation bearbeiten
export async function updateOrganizationAction(
  _prevState: UpdateOrganizationState,
  formData: FormData,
): Promise<UpdateOrganizationState> {
  const result = updateOrganizationSchema.safeParse({
    organizationId: formData.get("organizationId"),
    name: formData.get("name"),
    status: formData.get("status"),
  });

  if (!result.success) {
    return {error: result.error.issues[0].message};
  }

  const {organizationId, name, status} = result.data;
  const supabase = await createClient();

  const {error} = await supabase.rpc("admin_update_organization", {
    _org_id: organizationId,
    _name: name,
    _status: status,
  });

  if (error) {
    return {
      error: "Die Organisation konnte nicht aktualisiert werden.",
    };
  }

  revalidatePath("/admin");
  revalidatePath("/admin/organizations");

  redirect("/admin/organizations");
}

export async function logoutAction() {
  const supabase = await createClient();

  const {error} = await supabase.auth.signOut();

  if (error) {
    throw new Error("Abmelden fehlgeschlagen.");
  }

  redirect("/login");
}
