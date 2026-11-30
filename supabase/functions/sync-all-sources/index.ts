// AsaFind Phase 8 - sync-all-sources : orchestrateur (appelle chaque connecteur)
// Pour l'instant : ReliefWeb uniquement. Ajouter d'autres connecteurs ici quand leur API/RSS est autorise.
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
serve(async (req) => {
  const base = Deno.env.get("SUPABASE_URL")!;
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const results: any[] = [];
  for (const fn of ["sync-reliefweb"]) {
    try { const r = await fetch(`${base}/functions/v1/${fn}`, { method: "POST", headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" }, body: "{}" }); results.push({ fn, status: r.status, body: await r.json().catch(()=>({})) }); }
    catch (e) { results.push({ fn, error: String(e) }); }
  }
  return new Response(JSON.stringify({ results }), { headers: { "Content-Type": "application/json" } });
});
