import {Suspense} from "react";
import {io} from "next/cache";
import Link from "next/link";
import {redirect} from "next/navigation";
import {ArrowLeft} from "lucide-react";
import {createClient} from "@/lib/supabase/server";
import {OrganizationTable} from "@/app/admin/_components/organization-table";
import type {Organization} from "@/app/admin/_components/organization-table";
import {CreateOrganizationForm} from "@/app/admin/_components/create-organization-form";
import {containerClasses} from "@/app/_lib/tailwind";

export default function OrganizationsPage() {
  return (
    <Suspense
      fallback={
        <p className="p-6 text-neutral-400">
          Organisationen werden geladen ...
        </p>
      }
    >
      <OrganizationsContent />
    </Suspense>
  );
}

async function OrganizationsContent() {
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
    <main className={containerClasses}>
      <header className="flex flex-col justify-start items-start gap-3 w-full">
        <Link
          href="/admin"
          className="inline-flex w-fit items-center gap-2 text-sm text-neutral-400 transition-colors hover:text-neutral-100"
        >
          <ArrowLeft size={16} />
          Zurück zum Adminbereich
        </Link>
        <h1 className="text-2xl font-bold text-neutral-100">
          Kundenorganisationen
        </h1>
        <p className="text-sm text-neutral-400">
          Übersicht und Verwaltung aller Kundenorganisationen.
        </p>
      </header>

      <section className="flex flex-col gap-4 w-full">
        <CreateOrganizationForm />
        <p className="text-sm text-neutral-400">
          Anzahl Organisationen:{" "}
          <strong className="text-neutral-100">{organizations.length}</strong>
        </p>

        <OrganizationTable organizations={organizations} />
      </section>
    </main>
  );
}
