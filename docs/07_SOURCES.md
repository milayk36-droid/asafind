# 7. Sources — Stratégie légale

## Priorité
1. API officielles / RSS autorisés (ex: ReliefWeb API — jobs pertinents Madagascar, à filtrer country=MDG)
2. Pages de recherche officielles en raccourci (si pas d'intégration autorisée)
3. Sites carrières entreprises / ONG / plateformes télétravail & stages — UNIQUEMENT avec autorisation / API / RSS

## À étudier en Phase 8 (ne pas inventer d'API)
- ReliefWeb API : https://reliefweb.int — documenter endpoint réel en Phase 8
- Emploi.mg et sources locales : vérifier ToS / contact partenariat avant toute intégration. Si refus / pas d'API -> bouton 'Voir sur Emploi.mg' vers recherche officielle.
- Autres : LinkedIn / Indeed / etc. : PAS de scraping, uniquement liens officiels si autorisé.

## Chaque offre stocke
source_id, source name affichée, original_url, last_verified_at, external_id
