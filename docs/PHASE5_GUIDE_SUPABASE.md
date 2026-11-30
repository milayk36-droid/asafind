# Phase 5 — Guide Supabase (pas à pas)

## 1. Créer le projet
1. Aller sur https://supabase.com/dashboard > New Project
2. Nom: AsaFind | Région: la plus proche (ex: EU West) | Mot de passe DB fort (à garder hors du repo)
3. Attendre la création (~2 min)

## 2. Appliquer le SQL
Dashboard > SQL Editor > New Query > copier `supabase/migrations/20260101000001_init_asafind.sql` > Run
Puis `20260101000002_seed_sources.sql` > Run
Vérifier: Table Editor > 8 tables visibles, RLS activé.

## 3. Récupérer les clés
Dashboard > Settings > API :
- Project URL -> SUPABASE_URL
- anon public -> SUPABASE_ANON_KEY
Copier dans `.env` (jamais commiter, jamais mettre SERVICE_ROLE dans Flutter).

## 4. Connecter Flutter
```
cp .env.example .env
# remplir les 2 valeurs
flutter pub get
flutter run
```
Si .env vide -> mode démo (mock). Si rempli -> données réelles Supabase.

## 5. Tester RLS
- Sans login: SELECT jobs (status=active) OK, SELECT security_questions = 0 ligne / refus.
- Avec login: favorites/saved_searches/notifications = uniquement les vôtres.
- INSERT jobs depuis Flutter = refus (normal, Edge Functions seules en Phase 8).

## 6. Edge Functions (Phase 7-8)
`supabase functions deploy search-jobs` (après `supabase link`).
verify-security-answer et sync-reliefweb = contrats, implémentation Phase 6 / 8.

## Sécurité
- SERVICE_ROLE_KEY = serveur uniquement, jamais dans l'app.
- Ne jamais désactiver RLS.
- Ne jamais exposer answer_hash.
