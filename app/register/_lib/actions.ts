"use server";

import {z} from "zod";
import {createClient} from "@/lib/supabase/server";

const registerSchema = z
  .object({
    email: z.email("Bitte eine gültige E-Mail-Adresse eingeben."),
    password: z
      .string()
      .min(8, "Das Passwort muss mindestens 8 Zeichen haben."),
    confirmPassword: z.string(),
  })
  .refine((data) => data.password === data.confirmPassword, {
    message: "Die Passwörter stimmen nicht überein.",
    path: ["confirmPassword"],
  });

export type RegisterState = {
  error?: string;
  success?: string;
};

export async function registerAction(
  _prevState: RegisterState,
  formData: FormData,
): Promise<RegisterState> {
  const result = registerSchema.safeParse({
    email: formData.get("email"),
    password: formData.get("password"),
    confirmPassword: formData.get("confirmPassword"),
  });

  if (!result.success) {
    return {
      error: result.error.issues[0].message,
    };
  }

  const {email, password} = result.data;

  const supabase = await createClient();

  const {error} = await supabase.auth.signUp({
    email,
    password,
  });

  if (error) {
    return {error: error.message};
  }

  return {
    success: "Registrierung erfolgreich! Bitte prüfe dein E-Mail-Postfach.",
  };
}
