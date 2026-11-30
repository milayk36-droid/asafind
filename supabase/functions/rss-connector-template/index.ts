// AsaFind Phase 8 - TEMPLATE connecteur RSS autorise
// Copier ce fichier pour chaque flux RSS autorise (ex: UN Jobs RSS, ONG RSS).
// Etapes : fetch RSS -> parse XML (regex simple, pas de lib lourde) -> normalize() identique a sync-reliefweb -> upsert (source_id, external_id) -> sync_logs.
// NE JAMAIS utiliser ce template pour scraper une page HTML sans autorisation.
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
serve(async (_req) => new Response(JSON.stringify({ message: "Template - a adapter par flux RSS autorise. Voir docs/PHASE8_SOURCES.md" }), { headers: { "Content-Type": "application/json" } }));
