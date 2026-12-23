import {Suspense} from "react";
import {io} from "next/cache";
import Link from "next/link";
import {redirect} from "next/navigation";
import {ArrowLeft, Trash2} from "lucide-react";
import {createClient} from "@/lib/supabase/server";
import {containerClasses} from "@/app/_lib/tailwind";

type PageProps = {
  params: Promise<{id: string}>;
};

export default function DeleteOrganizationPage({params}: PageProps) {
  return (
    <Suspense
      fallback={<p className="p-6 text-neutral-400">Seite wird geladen ...</p>}
    >
      <DeleteOrganizationContent params={params} />
    </Suspense>
  );
}

async function DeleteOrganizationContent({params}: PageProps) {
  await io();

  const {id} = await params;
  const supabase = await createClient();

  const {data} = await supabase.auth.getClaims();

  if (!data?.claims) {
    redirect("/login");
  }

  const {data: isSuperAdmin, error: roleError} =
    await supabase.rpc("is_super_admin");

  if (roleError || !isSuperAdmin) {
    redirect("/dashboard");
  }

  return (
    <main className={containerClasses}>
      <header className="flex flex-col gap-3">
        <Link
          href="/admin/organizations"
          className="inline-flex w-fit items-center gap-2 text-sm text-neutral-400 transition-colors hover:text-neutral-100"
        >
          <ArrowLeft size={16} />
          Zurück zur Organisationsübersicht
        </Link>

        <div>
          <h1 className="text-2xl font-bold text-neutral-100">
            Organisation löschen
          </h1>
          <p className="mt-1 text-sm text-neutral-400">
            Löschfunktion noch nicht implementiert.
          </p>
        </div>
      </header>

      <section className="flex w-full max-w-2xl flex-col gap-4 rounded-lg border border-neutral-700 bg-neutral-950 p-5">
        <div className="flex items-center gap-3">
          <Trash2 size={22} className="text-neutral-400" />
          <h2 className="font-semibold text-neutral-100">
            Löschfunktion in Vorbereitung
          </h2>
        </div>

        <p className="text-sm text-neutral-400">
          Die endgültige Löschfunktion wird später mit einer sicheren
          Datenbankfunktion und einer zusätzlichen Bestätigung umgesetzt.
        </p>

        <p className="text-xs text-neutral-500">Organisations-ID: {id}</p>

        <div>
          <Link
            href="/admin/organizations"
            className="inline-flex items-center justify-center rounded-md border border-neutral-700 px-3 py-2 text-sm text-neutral-300 transition-colors hover:bg-neutral-800"
          >
            Zurück
          </Link>
        </div>
      </section>
    </main>
  );
}
