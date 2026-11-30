// AsaFind Phase 6 - verify-security-answer (SERVEUR UNIQUEMENT)
// POST { step: 'get_question'|'verify_and_reset', identifier, answer?, new_password? }
// Rate-limit: 5 tentatives / 15 min par identifier (table rate_limits a creer si besoin, ici en memoire + log)
// IMPORTANT: utilise SUPABASE_SERVICE_ROLE_KEY (jamais dans Flutter) + bcrypt pour comparer answer_hash.
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import * as bcrypt from "https://deno.land/x/bcrypt@v0.4.1/mod.ts";
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
const attempts = new Map<string, {count:number, first:number}>();
function rateLimited(key: string): boolean {
  const now = Date.now(); const e = attempts.get(key);
  if (!e) { attempts.set(key, {count:1, first:now}); return false; }
  if (now - e.first > 15*60*1000) { attempts.set(key, {count:1, first:now}); return false; }
  e.count++; return e.count > 5;
}
serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const body = await req.json();
    const supabaseAdmin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    if (body.step === "get_question") {
      const { data } = await supabaseAdmin.rpc("get_security_question", { p_identifier: body.identifier });
      // Ne jamais reveler si le compte existe : si vide, retourner une question generique
      const q = data?.[0]?.question ?? "Question de securite";
      return new Response(JSON.stringify({ question: q }), { headers: { ...cors, "Content-Type": "application/json" } });
    }
    if (body.step === "verify_and_reset") {
      if (rateLimited(body.identifier)) return new Response(JSON.stringify({ error: "Trop de tentatives. Reessayez dans 15 minutes." }), { status: 429, headers: cors });
      const { data: profile } = await supabaseAdmin.from("profiles").select("id").or(`email.eq.${body.identifier},username.eq.${body.identifier}`).maybeSingle();
      if (!profile) return new Response(JSON.stringify({ error: "Reponse incorrecte." }), { status: 401, headers: cors });
      const { data: sq } = await supabaseAdmin.from("security_questions").select("answer_hash").eq("user_id", profile.id).maybeSingle();
      if (!sq) return new Response(JSON.stringify({ error: "Reponse incorrecte." }), { status: 401, headers: cors });
      const ok = await bcrypt.compare(body.answer ?? "", sq.answer_hash);
      if (!ok) return new Response(JSON.stringify({ error: "Reponse incorrecte." }), { status: 401, headers: cors });
      // Reponse correcte -> reset mot de passe via Admin API
      const { error } = await supabaseAdmin.auth.admin.updateUserById(profile.id, { password: body.new_password });
      if (error) throw error;
      return new Response(JSON.stringify({ success: true }), { headers: { ...cors, "Content-Type": "application/json" } });
    }
    return new Response(JSON.stringify({ error: "step invalide" }), { status: 400, headers: cors });
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500, headers: cors }); }
});
