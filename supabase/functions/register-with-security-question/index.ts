// AsaFind Phase 6 - register-with-security-question
// POST { email, password, full_name, username, question, answer }
// Cree l'utilisateur via Admin API, cree profile + security_questions avec answer_hash bcrypt (service_role uniquement).
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import * as bcrypt from "https://deno.land/x/bcrypt@v0.4.1/mod.ts";
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const b = await req.json();
    if (!b.email || !b.password || !b.username || !b.question || !b.answer) return new Response(JSON.stringify({ error: "Champs manquants" }), { status: 400, headers: cors });
    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    // Unicite pseudo/email
    const { data: existing } = await admin.from("profiles").select("id").or(`email.eq.${b.email},username.eq.${b.username}`).maybeSingle();
    if (existing) return new Response(JSON.stringify({ error: "Pseudo ou email deja utilise." }), { status: 409, headers: cors });
    const { data: user, error } = await admin.auth.admin.createUser({ email: b.email, password: b.password, email_confirm: true, user_metadata: { username: b.username, full_name: b.full_name } });
    if (error) throw error;
    const hash = await bcrypt.hash(b.answer);
    await admin.from("profiles").upsert({ id: user.user!.id, username: b.username, full_name: b.full_name, email: b.email });
    await admin.from("security_questions").upsert({ user_id: user.user!.id, question: b.question, answer_hash: hash });
    return new Response(JSON.stringify({ success: true, user_id: user.user!.id }), { headers: { ...cors, "Content-Type": "application/json" } });
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500, headers: cors }); }
});
