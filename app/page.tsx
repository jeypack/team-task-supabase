import {redirect} from "next/navigation";
import {createClient} from "@/lib/supabase/server";

export default async function Home() {
  const supabase = await createClient();

  const {data} = await supabase.auth.getClaims();

  if (!data?.claims) {
    redirect("/login");
  }

  const {data: isSuperAdmin, error} = await supabase.rpc("is_super_admin");

  if (!error && isSuperAdmin) {
    redirect("/admin");
  }

  redirect("/dashboard");
}
