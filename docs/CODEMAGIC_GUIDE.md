# Compiler sans rien installer - Codemagic (recommande)
Oui, c'est possible. Codemagic compile ton projet Flutter dans le cloud, depuis GitHub.

## Ce qu'il faut (gratuit au debut)
1. Compte GitHub (gratuit)
2. Compte Codemagic (gratuit, quota mensuel, carte non requise pour commencer)
3. Pour Android APK : RIEN d'autre. Codemagic signe en mode debug/release non-Play.
4. Pour iPhone IPA : compte Apple Developer (99$/an) + Team ID + certificats. Sans ca, iOS ne peut pas etre installe sur un vrai iPhone (regle Apple, pas Codemagic).

## Etapes - Android APK en 10 minutes
1. Sur GitHub : New Repository > Nom : AsaFind > Private ou Public
2. Uploader le contenu du ZIP AsaFind (tout le dossier) sur GitHub.
   - IMPORTANT : ne pas uploader .env avec de vraies cles secretes. Mettre SUPABASE_URL / ANON_KEY dans Codemagic > Environment variables.
   - Ajouter un fichier .env dans Codemagic ou utiliser --dart-define.
3. Aller sur codemagic.io > Add application > Choisir GitHub > Choisir AsaFind
4. Codemagic detecte automatiquement codemagic.yaml (deja dans ce ZIP).
5. Choisir workflow : "AsaFind Android APK" > Start build
6. Attendre 5-10 min > Onglet Artifacts > Telecharger app-release.apk
7. Envoyer l'APK sur ton telephone (WhatsApp / Drive) > Ouvrir > Installer.

## Etapes - iPhone IPA
1. Meme repo GitHub.
2. Sur Codemagic : iOS code signing : connecter Apple Developer, ajouter Team ID dans ios/ExportOptions.plist (remplacer YOUR_TEAM_ID), certificats + provisioning profile.
3. Lancer workflow "AsaFind iOS IPA" > Telecharger .ipa > Installer via TestFlight (recommande) ou Apple Configurator.
Sans compte Apple Developer : tu peux compiler pour simulateur uniquement, pas installable sur un vrai iPhone.

## Alternative gratuite : GitHub Actions
Le projet contient deja .github/workflows/flutter-ci.yml. Tu peux ajouter un job "build apk" qui uploade l'APK en Artifact GitHub, sans Codemagic. Demande-moi si tu veux cette version.

## Securite
- Ne jamais mettre SERVICE_ROLE_KEY dans GitHub / Codemagic / Flutter. Uniquement SUPABASE_URL + ANON_KEY.
- Ne jamais commiter .env. Utiliser Environment variables Codemagic.
