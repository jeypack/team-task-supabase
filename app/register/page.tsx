"use client";

import Link from "next/link";
import {useActionState} from "react";
import {registerAction, type RegisterState} from "@/app/register/_lib/actions";
import {buttonClasses, inputClasses} from "@/app/_lib/tailwind";

const initialState: RegisterState = {};

export default function RegisterPage() {
  const [state, formAction, pending] = useActionState(
    registerAction,
    initialState,
  );

  return (
    <main className="flex min-h-screen items-center justify-center p-6">
      <div className="w-full max-w-sm space-y-6 border border-neutral-500 rounded-lg p-6 shadow-md">
        <div className="space-y-2 text-center">
          <h1 className="text-2xl font-bold">Team Tasks</h1>
          <p className="text-sm text-neutral-500">Erstelle dein Konto.</p>
        </div>

        <form action={formAction} className="space-y-4">
          <div className="space-y-1">
            <label htmlFor="email" className="text-sm font-medium">
              E-Mail
            </label>
            <input
              id="email"
              name="email"
              type="email"
              autoComplete="email"
              required
              className={inputClasses + " rounded-md border border-neutral-500"}
            />
          </div>

          <div className="space-y-1">
            <label htmlFor="password" className="text-sm font-medium">
              Passwort
            </label>
            <input
              id="password"
              name="password"
              type="password"
              autoComplete="new-password"
              required
              minLength={8}
              className={inputClasses + " rounded-md border border-neutral-500"}
            />
          </div>

          <div className="space-y-1">
            <label htmlFor="confirmPassword" className="text-sm font-medium">
              Passwort bestätigen
            </label>
            <input
              id="confirmPassword"
              name="confirmPassword"
              type="password"
              autoComplete="new-password"
              required
              minLength={8}
              className={inputClasses + " rounded-md border border-neutral-500"}
            />
          </div>

          {state.error && <p className="text-sm text-red-600">{state.error}</p>}

          {state.success && (
            <p className="text-sm text-green-600">{state.success}</p>
          )}

          <button
            type="submit"
            disabled={pending}
            className={buttonClasses}
          >
            {pending ? "Registrierung läuft ..." : "Registrieren"}
          </button>
        </form>

        <p className="text-center text-sm text-neutral-500">
          Bereits registriert?{" "}
          <Link href="/login" className="font-medium text-blue-600">
            Anmelden
          </Link>
        </p>
      </div>
    </main>
  );
}
