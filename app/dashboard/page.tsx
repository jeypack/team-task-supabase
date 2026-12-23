import {Suspense} from "react";
import {io} from "next/cache";
import {logoutAction} from "./_lib/actions";
import {redirect} from "next/navigation";
import {createClient} from "@/lib/supabase/server";
import {containerClasses, buttonClasses} from "@/app/_lib/tailwind";

export default function DashboardPage() {
  return (
    <Suspense fallback={<p className="p-6">Dashboard wird geladen ...</p>}>
      <DashboardContent />
    </Suspense>
  );
}

async function DashboardContent() {
  await io();

  const supabase = await createClient();

  const {data} = await supabase.auth.getClaims();

  if (!data?.claims) {
    redirect("/login");
  }

  return (
    <main className={containerClasses}>
      <h1 className="text-2xl font-bold">Team Tasks</h1>

      <p>Du bist angemeldet.</p>

      <form action={logoutAction}>
        <button type="submit" className={buttonClasses}>
          Abmelden
        </button>
      </form>
    </main>
  );
}
