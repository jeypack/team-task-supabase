import Link from "next/link";
import {Suspense} from "react";
import {io} from "next/cache";
import {redirect} from "next/navigation";
import {Building2, Users, Settings} from "lucide-react";
import {createClient} from "@/lib/supabase/server";
import {logoutAction} from "@/app/admin/_lib/actions";
import {containerClasses, buttonClasses} from "@/app/_lib/tailwind";

export default function AdminPage() {
  return (
    <Suspense
      fallback={
        <p className="p-6 text-neutral-400">Adminbereich wird geladen ...</p>
      }
    >
      <AdminContent />
    </Suspense>
  );
}

async function AdminContent() {
  await io();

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

  const {data: organizations, error: organizationError} = await supabase.rpc(
    "admin_list_organizations",
  );

  if (organizationError) {
    throw new Error("Organisationen konnten nicht geladen werden.");
  }

  const organizationCount = organizations?.length ?? 0;

  return (
    <main className={containerClasses}>
      <header className="flex items-center justify-between gap-4 w-full">
        <div>
          <h1 className="text-2xl font-bold text-neutral-100">
            Team Tasks – Administration
          </h1>
          <p className="text-sm text-neutral-400">Plattformverwaltung</p>
        </div>

        <form action={logoutAction}>
          <button type="submit" className={buttonClasses}>
            Abmelden
          </button>
        </form>
      </header>

      <section className="flex flex-col gap-4">
        <h2 className="text-xl font-semibold text-neutral-100">Übersicht</h2>

        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <Link
            href="/admin/organizations"
            className="rounded-lg border border-neutral-800 bg-neutral-950 p-5 transition-colors hover:bg-neutral-900"
          >
            <Building2 size={24} className="mb-3 text-neutral-400" />

            <h3 className="font-semibold text-neutral-100">
              Kundenorganisationen
            </h3>

            <p className="mt-1 text-sm text-neutral-400">
              Organisationen verwalten und bearbeiten.
            </p>

            <p className="mt-4 text-2xl font-semibold text-neutral-100">
              {organizationCount}
            </p>

            <p className="text-xs text-neutral-500">
              Registrierte Organisationen
            </p>
          </Link>

          <div className="rounded-lg border border-neutral-800 bg-neutral-950 p-5 opacity-60">
            <Users size={24} className="mb-3 text-neutral-400" />

            <h3 className="font-semibold text-neutral-100">
              Benutzerverwaltung
            </h3>

            <p className="mt-1 text-sm text-neutral-400">
              Plattformbenutzer verwalten.
            </p>

            <p className="mt-4 text-xs text-neutral-500">
              Noch nicht implementiert
            </p>
          </div>

          <div className="rounded-lg border border-neutral-800 bg-neutral-950 p-5 opacity-60">
            <Settings size={24} className="mb-3 text-neutral-400" />

            <h3 className="font-semibold text-neutral-100">Einstellungen</h3>

            <p className="mt-1 text-sm text-neutral-400">
              Plattformkonfiguration verwalten.
            </p>

            <p className="mt-4 text-xs text-neutral-500">
              Noch nicht implementiert
            </p>
          </div>
        </div>
      </section>
    </main>
  );
}
