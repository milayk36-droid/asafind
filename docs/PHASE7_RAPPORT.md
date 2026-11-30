# Phase 7 - Moteur de recherche
Livre : SearchFilter (query, location, category, contrat, mode, experience, tri, pagination), SupabaseJobDatasource.searchAdvanced (Edge Function + fallback), JobRepository.searchAdvanced + saveSearch, Riverpod providers (filter, history, results), SearchScreen v2 (ville, 4 dropdowns, tri, historique, charger plus, enregistrer recherche).
Edge Function search-jobs v2 : plein texte titre/entreprise/description, filtres, tri recents/deadline, pagination, exclusion expirees (expires_at < now).
Tests : recherche 'Flutter' -> resultats filtres, ville Antananarivo, tri, pagination, recherche vide -> EmptyState, sans backend -> mock.
Prochaine : Phase 8 Connecteurs de sources.
