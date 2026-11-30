# 8. Auth & Sécurité

## Inscription
Nom complet, pseudo unique, email, mot de passe + confirmation, question de sécurité (liste prédéfinie), réponse, CGU + Confidentialité.
Vérification unicité pseudo/email (serveur).

## Connexion
Identifiant = email OU pseudo + mot de passe. Bouton afficher/masquer, liens Inscription / Mot de passe oublié.
Erreurs génériques : 'Identifiant ou mot de passe incorrect' (ne jamais révéler existence compte).

## Mot de passe oublié — QUESTION DE SÉCURITÉ UNIQUEMENT (choix client)
Flux : Identifiant -> Question affichée -> Réponse -> Vérif SERVEUR (Edge Function) -> Nouveau mot de passe -> Connexion.
Sécurité : answer_hash (argon2/bcrypt) via Edge Function, jamais en clair, jamais retourné au client, jamais de modification directe Flutter.
Rate-limit : max 5 tentatives / 15 min / compte+IP, délai exponentiel, journalisation.
Reset via fonction SECURITY DEFINER + service_role côté serveur uniquement (Supabase Auth n'a pas de reset natif par question — mécanisme complémentaire à construire en Phase 6).

⚠️ AVERTISSEMENT À AFFICHER DANS L'APP : La récupération par question secrète seule est MOINS sécurisée qu'un email vérifié. Recommandé : réponse longue, non devinable, différente du mot de passe. Option future : ajouter email vérifié.

## Profil / Compte
Modifier nom/pseudo/préférences/langue/notifs/mot de passe, déconnexion, suppression compte (RGPD, suppression données liées).
HTTPS, RLS, validation serveur, contrôle URL externes (allowlist https), pas de secrets en client.
