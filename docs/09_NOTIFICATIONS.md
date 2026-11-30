# 9. Notifications & Alertes

## Recherches enregistrées
Métier, ville/région, catégorie, contrat, mode. notifications_enabled, fréquence (immédiate / quotidienne).

## Types
Nouvelle offre correspondante | Nouveau stage | Nouveau télétravail | Rappel deadline (si connue) | Mise à jour favori

## Implémentation
FCM Android + APNs iOS, token stocké dans profiles (table device_tokens en Phase 9), Edge Function de matching (nouvelle job -> saved_searches -> notification, déduplication user+job).
Gestion : on/off, catégories, fréquence, historique, lu/non lu, navigation vers offre.
Anti-spam : 1 notif par (user, job), regroupement quotidien si >5.
Permissions : demande au moment opportun, respect refus.
