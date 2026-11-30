# 6. Moteur de recherche hybride

## Recherche locale (Postgres)
Filtres : métier/titre, entreprise, mot-clé, secteur, ville, région, contrat, mode (sur place/distance/hybride), expérience, études, date, salaire si dispo.
Tri : Plus récents | Pertinence (tsvector FR) | Date limite | Type.
Pagination : 20/page, cursor published_at.

## Recherche externe (serveur uniquement)
Edge Functions : API autorisées + RSS autorisés -> normalisation -> déduplication (external_id+source, + titre+entreprise+url) -> cache 15-30 min -> enregistrement source originale.
Jamais de scraping depuis Flutter, jamais de clé secrète côté client.

## Règles
- Expirées : expires_at < now OU last_verified_at > 30j -> status expired, non affichée par défaut, favori marqué 'Expirée'
- Doublons : ne pas afficher 2 fois la même annonce
- Erreurs : timeout, source indisponible -> message explicite, résultats locaux affichés
