// AsaFind Phase 9 - check-new-jobs : verifie les saved_searches avec notifications_enabled et cree des notifications
// A appeler apres chaque sync (ou cron). Pour chaque recherche enregistree, si une offre active publiee recemment correspond (keywords/location/emploi), inserer notification si pas deja notifie.
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
serve(async (req) => {
  const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: searches } = await admin.from("saved_searches").select("*").eq("notifications_enabled", true);
    let created = 0;
    for (const s of searches ?? []) {
      const since = new Date(Date.now() - 24*60*60*1000).toISOString();
      let q = admin.from("jobs").select("id,title,company,location,employment_type,work_mode").eq("status","active").gte("published_at", since);
      if (s.keywords) q = q.or(`title.ilike.%${s.keywords}%,company.ilike.%${s.keywords}%`);
      if (s.location) q = q.ilike("location", `%${s.location}%`);
      if (s.employment_type) q = q.eq("employment_type", s.employment_type);
      const { data: jobs } = await q;
      for (const j of jobs ?? []) {
        const { data: existing } = await admin.from("notifications").select("id").eq("user_id", s.user_id).eq("job_id", j.id).maybeSingle();
        if (existing) continue;
        await admin.from("notifications").insert({ user_id: s.user_id, job_id: j.id, title: "Nouvelle offre : ${j.title}", message: `${j.company} - ${j.location}` });
        created++;
      }
    }
    return new Response(JSON.stringify({ success: true, created, searches: searches?.length ?? 0 }), { headers: { ...cors, "Content-Type": "application/json" } });
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500, headers: cors }); }
});
