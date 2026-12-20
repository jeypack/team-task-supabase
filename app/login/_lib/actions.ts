"use server";

import {redirect} from "next/navigation";
import {createClient} from "@/lib/supabase/server";

type LoginState = {
  error: string;
};

export async function loginAction(
  _prevState: LoginState,
  formData: FormData,
): Promise<LoginState> {
  const email = (formData.get("email") as string)?.trim();
  const password = formData.get("password") as string;

  if (!email || !password) {
    return {error: "Bitte E-Mail und Passwort eingeben."};
  }

  const supabase = await createClient();

  const {error} = await supabase.auth.signInWithPassword({
    email,
    password,
  });

  if (error) {
    return {error: "E-Mail oder Passwort ist nicht korrekt."};
  }

  // Systemrolle prüfen
  const {data: isSuperAdmin, error: roleError} =
    await supabase.rpc("is_super_admin");

  if (roleError) {
    return {error: "Die Benutzerberechtigung konnte nicht geprüft werden."};
  }

  redirect(isSuperAdmin ? "/admin" : "/dashboard");
}
