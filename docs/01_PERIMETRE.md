# 1. Périmètre fonctionnel — AsaFind

## Vision
Moteur de recherche + agrégateur d'offres d'emploi pour Madagascar. AsaFind NE recrute pas, NE publie pas ses propres offres. Il centralise des annonces externes autorisées et redirige vers le site original pour postuler.

## MVP (Phases 2-9)
- Recherche sans inscription, consultation, filtres, tri, détails, favoris locaux
- Auth optionnelle : favoris sync, recherches enregistrées, alertes
- Auth par email OU pseudo + mot de passe, récupération par question de sécurité (serveur)
- FR + EN, navigation 5 onglets, responsive Android/iOS

## Catégories strictement séparées
Emploi (CDI/CDD/Temps partiel/Temporaire/Débutant/Expérimenté/Sans expérience) | Télétravail/Freelance/Missions | Stages (académique/pro/fin d'études/rémunéré/non rémunéré/distance/présentiel) | Volontariat / Formation pro avec emploi
-> Un badge catégorie unique par offre, jamais de confusion.

## Hors MVP (préparé, non intégré)
AdMob, Premium, aide CV / lettre, partenariats. Recherche essentielle JAMAIS payante.

## Règles d'or
- Jamais inventer d'offre, jamais de lien sans annonce vérifiable
- Offre internationale à distance : pays éligibles UNIQUEMENT si source l'indique
- Respect ToS sources, pas de contournement, pas de scraping non autorisé
- Pas de clés secrètes dans Flutter
