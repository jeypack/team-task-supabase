"use client";

import Link from "next/link";
import {CircleAlert, House, RotateCcw} from "lucide-react";
import {buttonClasses} from "@/app/_lib/tailwind";

type ErrorPageProps = {
  error: Error & {digest?: string};
  reset: () => void;
};

export default function ErrorPage({error, reset}: ErrorPageProps) {
  return (
    <main className="flex min-h-screen items-center justify-center bg-black p-6">
      <section className="w-full max-w-md rounded-lg border border-neutral-800 bg-neutral-950 p-6 text-center shadow-xl sm:p-8">
        <div className="mx-auto flex size-14 items-center justify-center rounded-full border border-red-950 bg-red-950/30 text-red-400">
          <CircleAlert size={28} />
        </div>

        <p className="mt-5 text-sm font-medium text-neutral-500">Fehler</p>

        <h1 className="mt-2 text-2xl font-bold text-neutral-100">
          Etwas ist schiefgelaufen
        </h1>

        <p className="mt-3 text-sm leading-6 text-neutral-400">
          Beim Laden der Seite ist ein unerwarteter Fehler aufgetreten.
        </p>

        {process.env.NODE_ENV === "development" && error.message && (
          <p className="mt-4 max-h-28 overflow-auto rounded-md border border-neutral-800 bg-neutral-900 px-3 py-2 text-left text-xs text-red-300">
            {error.message}
          </p>
        )}

        <div className="mt-6 flex flex-col-reverse gap-3 sm:flex-row sm:justify-center">
          <Link
            href="/"
            className={`${buttonClasses} inline-flex items-center justify-center gap-2 px-4 py-2`}
          >
            <House size={16} />
            Zur Startseite
          </Link>

          <button
            type="button"
            onClick={reset}
            className={`${buttonClasses} inline-flex items-center justify-center gap-2 px-4 py-2`}
          >
            <RotateCcw size={16} />
            Erneut versuchen
          </button>
        </div>
      </section>
    </main>
  );
}
