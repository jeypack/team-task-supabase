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
  email: z
    .string()
    .trim()
    .pipe(z.email("Bitte eine gültige E-Mail-Adresse eingeben.")),
});

export type CreateOrganizationState = {
  error?: string;
  success?: string;
};

export async function createOrganizationAction(
  _prevState: CreateOrganizationState,
  formData: FormData,
): Promise<CreateOrganizationState> {
  const result = createOrganizationSchema.safeParse({
    name: formData.get("name"),
    email: formData.get("email"),
  });

  if (!result.success) {
    return {error: result.error.issues[0].message};
  }

  const {name, email} = result.data;
  const supabase = await createClient();

  // Registrierten Benutzer anhand der E-Mail-Adresse suchen.
  const {data: users, error: searchError} = await supabase.rpc(
    "admin_find_user_by_email",
    {_email: email},
  );

  if (searchError) {
    return {error: "Der Benutzer konnte nicht gesucht werden."};
  }

  const owner = users?.[0];

  if (!owner) {
    return {
      error:
        "Unter dieser E-Mail-Adresse wurde kein registrierter Benutzer gefunden.",
    };
  }

  // Organisation mit dem gefundenen Benutzer als Owner anlegen.
  const {error: createError} = await supabase.rpc("admin_create_organization", {
    _name: name,
    _owner_user_id: owner.user_id,
  });

  if (createError) {
    return {error: "Die Organisation konnte nicht angelegt werden."};
  }

  revalidatePath("/admin");

  return {
    success: `Die Organisation "${name}" wurde erfolgreich angelegt.`,
  };
}

export async function logoutAction() {
  const supabase = await createClient();

  const {error} = await supabase.auth.signOut();

  if (error) {
    throw new Error("Abmelden fehlgeschlagen.");
  }

  redirect("/login");
}
