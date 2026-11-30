# Phase 13 - Mode 100% Internet / Offres reelles
Principe : AsaFind Web fonctionne UNIQUEMENT avec internet, pour afficher des offres REELLES.

## Ce qui change
- AppConfig.requireInternet = true, showDemoJobs = false
- En production : AUCUNE offre demo. Si pas de backend ou pas d'internet -> message clair, pas de fausses offres.
- InternetBanner : bandeau rouge "Connexion internet requise..." + bouton Actualiser, visible quand hors-ligne.
- OnlineSearchScreen : enveloppe SearchScreen avec detection connectivite (connectivity_plus).
- Recherche : Supabase -> Edge Function search-jobs v2 (temps reel) -> si echec, liste vide + message, jamais d'offres inventees.

## Pourquoi 100% internet ?
- Offres Facebook / LinkedIn / Google / ReliefWeb : il faut internet pour aller les chercher.
- Offres reelles = offres dans Supabase, synchronisees via API/RSS autorises + offres manuelles validees.
- Sans internet, on ne peut pas garantir que l'offre existe encore.

## A faire pour avoir des offres reelles
1. Supabase PROD configure (.env)
2. Lancer sync-reliefweb (1ere sync)
3. Ajouter + valider 10-20 offres manuelles (Facebook / LinkedIn / Emploi.mg)
4. Deployer Web sur Netlify / Vercel en HTTPS
5. Tester : couper internet -> bandeau rouge ; remettre internet -> Actualiser -> offres reelles reapparaissent.

## Deploiement Web 100% Internet
flutter build web --release  (ou Codemagic workflow AsaFind Web PWA)
Deployer build/web/ sur Netlify / Vercel (HTTPS obligatoire).
