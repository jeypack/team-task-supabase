import Link from "next/link";
import {FileQuestion, House} from "lucide-react";
import {buttonClasses} from "@/app/_lib/tailwind";

export default function NotFound() {
  return (
    <main className="flex min-h-screen items-center justify-center bg-black p-6">
      <section className="w-full max-w-md rounded-lg border border-neutral-800 bg-neutral-950 p-6 text-center shadow-xl sm:p-8">
        <div className="mx-auto flex size-14 items-center justify-center rounded-full border border-neutral-800 bg-neutral-900 text-neutral-300">
          <FileQuestion size={28} />
        </div>

        <p className="mt-5 text-sm font-medium text-neutral-500">404</p>

        <h1 className="mt-2 text-2xl font-bold text-neutral-100">
          Seite nicht gefunden
        </h1>

        <p className="mt-3 text-sm leading-6 text-neutral-400">
          Die gewünschte Seite existiert nicht oder wurde verschoben.
        </p>

        <Link
          href="/"
          className={`${buttonClasses} mt-6 inline-flex items-center justify-center gap-2 px-4 py-2`}
        >
          <House size={16} />
          Zur Startseite
        </Link>
      </section>
    </main>
  );
}
