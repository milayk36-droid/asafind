# Phase 8 - Connecteurs de sources
## Connecteurs implementes
1. sync-reliefweb (API officielle ReliefWeb, filtre country=Madagascar) - FONCTIONNEL
2. sync-all-sources (orchestrateur) - appelle chaque connecteur
3. rss-connector-template (a adapter par flux RSS autorise)
## Raccourcis (sans scraping)
Emploi.mg, LinkedIn, Indeed -> liens vers recherche officielle (lib/features/sources/sources_screen.dart + ExternalSources)
## Normalisation
title, company, description, location, country, employment_type (Stage si intern/stage sinon CDD), work_mode, published_at, expires_at (closing), external_id, original_url, last_verified_at.
## Deduplication
- DB : UNIQUE(source_id, external_id) + upsert
- Memoire : titre+entreprise+url normalises (lowercase, trim)
## Expiration
expires_at < now -> status=expired, exclues de search-jobs, favoris marques Expiree.
## Journalisation
sync_logs : status, imported_count, updated_count, error_message, created_at. sources.last_sync_at mis a jour.
## Deployer
supabase functions deploy sync-reliefweb
supabase functions deploy sync-all-sources
# Tester (curl ou Dashboard > Edge Functions > Invoke)
curl -X POST $SUPABASE_URL/functions/v1/sync-reliefweb -H "Authorization: Bearer $SERVICE_ROLE" -H "Content-Type: application/json" -d '{}'
# Automatisation (optionnel) : Supabase Dashboard > Edge Functions > Schedules (cron quotidien) ou pg_cron.
## Regles
Jamais de scraping HTML sans autorisation. Jamais de cle secrete dans Flutter. Toujours conserver original_url + nom source + last_verified_at.
