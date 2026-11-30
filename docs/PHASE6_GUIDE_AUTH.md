# Phase 6 - Guide Authentification
## 1. SQL
Executer supabase/migrations/20260101000003_auth_helpers.sql dans SQL Editor.
## 2. Edge Functions
supabase functions deploy register-with-security-question
supabase functions deploy verify-security-answer
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=... (jamais dans Flutter)
Note: bcrypt via Deno - si erreur, utiliser pgcrypto crypt() cote SQL en alternative.
## 3. Supabase Auth settings
Dashboard > Authentication > Providers > Email : Enable. Desactiver 'Confirm email' pour tests (ou laisser active en prod).
## 4. Tester
- Inscription : pseudo unique, email, question+reponse -> compte cree, profile + security_questions remplis, hash bcrypt (jamais en clair).
- Connexion : email OU pseudo.
- Mot de passe oublie : identifiant -> question -> reponse -> nouveau mot de passe -> connexion.
- Erreur connexion : message generique, ne revele pas l'existence du compte.
- Rate-limit : 6e tentative en 15 min -> 429.
- RLS : SELECT security_questions depuis Flutter = bloque.
## Avertissement
Question secrete seule = moins securise qu'email verifie. Recommander reponse longue. Future option : ajouter email verifie.
