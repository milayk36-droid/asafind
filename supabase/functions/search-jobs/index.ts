// AsaFind Phase 7 - search-jobs v2 : recherche plein texte + filtres + tri + pagination + exclusion expirees
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
serve(async (req) => {
  const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const body = await req.json().catch(()=>({}));
    const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } });
    const page = Math.max(1, Number(body.page ?? 1)); const limit = Math.min(50, Number(body.limit ?? 20));
    const from = (page-1)*limit; const to = from+limit-1;
    let q = supabase.from("jobs").select("*, sources(name, website_url)", { count: "exact" }).eq("status","active").or("expires_at.is.null,expires_at.gt.now()");
    if (body.query) { const kw = String(body.query).replace(/[%_,]/g,""); q = q.or(`title.ilike.%${kw}%,company.ilike.%${kw}%,description.ilike.%${kw}%`); }
    if (body.location) q = q.ilike("location", `%${body.location}%`);
    if (body.employment_type) q = q.eq("employment_type", body.employment_type);
    if (body.work_mode) q = q.eq("work_mode", body.work_mode);
    if (body.sort === "deadline") q = q.order("expires_at", { ascending: true, nullsFirst: false });
    else q = q.order("published_at", { ascending: false });
    const { data, error, count } = await q.range(from, to);
    if (error) throw error;
    return new Response(JSON.stringify({ data, count, page, limit }), { headers: { ...cors, "Content-Type": "application/json" } });
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500, headers: cors }); }
});
