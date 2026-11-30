# 2. Architecture

## Vue d'ensemble
[Flutter App (Material 3, Riverpod, GoRouter)]
  -> Supabase Auth | Supabase PostgreSQL (RLS) | Supabase Edge Functions (connecteurs, recherche, reset password sécurisé)
  -> FCM / APNs (push via Edge Function)
  -> url_launcher (Postuler sur site original) | shared_preferences / flutter_secure_storage

## Arborescence cible (Phase 2-4)
lib/
  main.dart
  app/app.dart, router.dart, theme/, localization/
  core/constants/, errors/, network/, services/, utils/, widgets/
  features/home/, search/, jobs/, favorites/, notifications/, authentication/, profile/, settings/
  data/models/, repositories/, datasources/
supabase/migrations/  supabase/functions/  sql/

## Choix techniques
- Riverpod : état prévisible, testable. GoRouter : deep-link, guards auth.
- Supabase : gratuit au démarrage, Postgres + RLS + Edge Functions Deno.
- Material 3 : thème clair, couleurs tokenisées.
- Cache : résultats recherche en cache court, favoris locaux avant sync.
- iOS : compilation macOS/Xcode ou Mac distant (Phase 11).
