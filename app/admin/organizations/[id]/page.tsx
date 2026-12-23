import {Suspense} from "react";
import {io} from "next/cache";
import Link from "next/link";
import {notFound, redirect} from "next/navigation";
import {ArrowLeft} from "lucide-react";
import {createClient} from "@/lib/supabase/server";
import {EditOrganizationForm} from "@/app/admin/_components/edit-organization-form";
import type {Organization} from "@/app/admin/_components/organization-table";
import {containerClasses} from "@/app/_lib/tailwind";

type PageProps = {
  params: Promise<{id: string}>;
};

export default function EditOrganizationPage({params}: PageProps) {
  return (
    <Suspense
      fallback={
        <p className="p-6 text-neutral-400">Organisation wird geladen ...</p>
      }
    >
      <EditOrganizationContent params={params} />
    </Suspense>
  );
}

async function EditOrganizationContent({params}: PageProps) {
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

  const {data: organizationData, error} = await supabase.rpc(
    "admin_list_organizations",
  );

  if (error) {
    throw new Error("Organisationen konnten nicht geladen werden.");
  }

  const organizations = (organizationData ?? []) as Organization[];
  const organization = organizations.find(
    (item) => item.organization_id === id,
  );
  console.log("organization", organization);

  if (!organization) {
    notFound();
  }

  return (
    <main className={containerClasses}>
      <header className="flex flex-col gap-3 w-full">
        <Link
          href="/admin/organizations"
          className="inline-flex w-fit items-center gap-2 text-sm text-neutral-400 transition-colors hover:text-neutral-100"
        >
          <ArrowLeft size={16} />
          Zurück zur Organisationsübersicht
        </Link>

        <div>
          <h1 className="text-2xl font-bold text-neutral-100">
            Organisation bearbeiten
          </h1>
          <p className="mt-1 text-sm text-neutral-400">
            Verwalte die Einstellungen von {organization.organization_name}.
          </p>
        </div>
      </header>

      <section className="w-full">
        <EditOrganizationForm organization={organization} />
      </section>
    </main>
  );
}
