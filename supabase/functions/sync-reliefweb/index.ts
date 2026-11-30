// AsaFind Phase 8 - sync-reliefweb : synchronisation API officielle ReliefWeb -> jobs
// API : https://api.reliefweb.int/v1/jobs?appname=asafind&filter[field]=country&filter[value]=Madagascar
// Deduplication : (source_id, external_id) UNIQUE + upsert. Journalisation : sync_logs.
// AUCUN scraping, AUCUNE cle secrete dans Flutter. Service_role uniquement.
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
function normalize(item: any) {
  const f = item.fields ?? item;
  const title = f.title ?? "Sans titre";
  const company = f.organization?.[0]?.name ?? f.source?.[0]?.name ?? "Organisation";
  const url = f.url ?? item.url ?? "";
  const published = f.date?.created ?? f.date?.posted ?? new Date().toISOString();
  const expires = f.date?.closing ?? null;
  const loc = f.country?.map((c:any)=>c.name).join(", ") ?? "Madagascar";
  // Categorie : emploi par defaut, stage si titre contient intern/stage
  const low = title.toLowerCase();
  const employment = low.includes("intern") || low.includes("stage") ? "Stage" : "CDD";
  return { title, company, description: f.body ?? f.description ?? "", location: loc, country: "Madagascar", employment_type: employment, work_mode: "Sur place", published_at: published, expires_at: expires, external_id: String(item.id ?? f.id ?? url), original_url: url, status: "active", last_verified_at: new Date().toISOString() };
}
function dedupKey(j: any){ return (j.title.trim().toLowerCase()+"|"+j.company.trim().toLowerCase()+"|"+j.original_url.trim().toLowerCase()); }
serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  const started = Date.now();
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  let imported = 0, updated = 0, skipped = 0;
  try {
    const { data: src } = await admin.from("sources").select("id").eq("name","ReliefWeb").maybeSingle();
    if (!src) throw new Error("Source ReliefWeb introuvable. Executer seed Phase 5.");
    const sourceId = src.id;
    const url = "https://api.reliefweb.int/v1/jobs?appname=asafind&limit=50&filter[field]=country&filter[value]=Madagascar&fields[include][]=title&fields[include][]=organization&fields[include][]=country&fields[include][]=url&fields[include][]=date&fields[include][]=body";
    const res = await fetch(url, { headers: { "Accept": "application/json" } });
    if (!res.ok) throw new Error("ReliefWeb API error: "+res.status);
    const json = await res.json();
    const items = json.data ?? [];
    const seen = new Set<string>();
    for (const item of items) {
      const j = normalize(item);
      if (!j.original_url) { skipped++; continue; }
      const key = dedupKey(j); if (seen.has(key)) { skipped++; continue; } seen.add(key);
      const { data: existing } = await admin.from("jobs").select("id").eq("source_id", sourceId).eq("external_id", j.external_id).maybeSingle();
      if (existing) { await admin.from("jobs").update({ ...j, source_id: sourceId }).eq("id", existing.id); updated++; }
      else { const { error } = await admin.from("jobs").insert({ ...j, source_id: sourceId }); if (error) skipped++; else imported++; }
    }
    // Marquer expirees : closing depassee
    await admin.from("jobs").update({ status: "expired" }).eq("source_id", sourceId).lt("expires_at", new Date().toISOString());
    await admin.from("sources").update({ last_sync_at: new Date().toISOString() }).eq("id", sourceId);
    await admin.from("sync_logs").insert({ source_id: sourceId, status: "success", imported_count: imported, updated_count: updated, error_message: `skipped=${skipped} duration_ms=${Date.now()-started}` });
    return new Response(JSON.stringify({ success: true, imported, updated, skipped, total: items.length }), { headers: { ...cors, "Content-Type": "application/json" } });
  } catch (e) {
    await admin.from("sync_logs").insert({ source_id: null, status: "error", imported_count: imported, updated_count: updated, error_message: String(e) });
    return new Response(JSON.stringify({ error: String(e) }), { status: 500, headers: cors });
  }
});
