import {Suspense} from "react";
import {io} from "next/cache";
import {redirect} from "next/navigation";
import {createClient} from "@/lib/supabase/server";
import {logoutAction} from "./_lib/actions";
import {OrganizationTable} from "./_components/organization-table";
import type {Organization} from "./_components/organization-table";
import {CreateOrganizationForm} from "./_components/create-organization-form";
import {buttonClasses} from "@/app/_lib/tailwind";

export default function AdminPage() {
  return (
    <Suspense fallback={<p className="p-6">Adminbereich wird geladen ...</p>}>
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

  const {data: organizationData, error: organizationError} = await supabase.rpc(
    "admin_list_organizations",
  );

  if (organizationError) {
    throw new Error("Organisationen konnten nicht geladen werden.");
  }

  const organizations = (organizationData ?? []) as Organization[];

  return (
    <main className="flex min-h-screen flex-col gap-8 p-6">
      <header className="flex items-center justify-between">
        <h1 className="text-2xl font-bold">Team Tasks – Administration</h1>

        <form action={logoutAction}>
          <button type="submit" className={buttonClasses}>
            Abmelden
          </button>
        </form>
      </header>

      <section className="flex flex-col gap-4">
        <div>
          <h2 className="text-xl font-semibold">Kundenorganisationen</h2>
          <p className="text-sm text-gray-500">
            Übersicht aller registrierten Kundenorganisationen.
          </p>
        </div>
        <CreateOrganizationForm />
        <p>
          Anzahl Organisationen: <strong>{organizations.length}</strong>
        </p>

        <OrganizationTable organizations={organizations} />
      </section>
    </main>
  );
}
