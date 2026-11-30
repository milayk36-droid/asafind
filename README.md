# AsaFind - PHASE 11 : RECHERCHE MULTI-SOURCES + AJOUT OFFRE
Version 1.1.0-phase11 | Phases 1-10 incluses
Nouveautes Phase 11 : Rechercher partout (Google Jobs + LinkedIn + Facebook + Emploi.mg en 1 mot-cle via liens officiels), Ajouter une offre vue sur Facebook/LinkedIn/Google (lien original obligatoire, status pending pour validation), 8 sources externes, SQL pending.
IMPORTANT : Le ZIP contient le CODE SOURCE. Pour installer sur Android : flutter build apk --release. Pour iPhone : Mac + Xcode, voir docs/BUILD_APK_IPA.md.
Prochaine : Phase 12 Validation admin + Notifications push.
## Compiler sans rien installer : Codemagic
Voir docs/CODEMAGIC_GUIDE.md. Pousser ce code sur GitHub > Codemagic > Workflow Android APK > Telecharger app-release.apk. iPhone = compte Apple Developer obligatoire.

## Version Web PWA (comme APK mobile)
Voir docs/WEB_GUIDE.md. flutter build web --release ou Codemagic workflow AsaFind Web PWA. Installer : Chrome > Ajouter a l'ecran d'accueil.
Avant tout : voir docs/AVANT_TOUT_CHECKLIST.md

## Phase 13 - 100% Internet / Offres reelles
Voir docs/PHASE13_INTERNET100.md. En production : aucune offre demo, bandeau hors-ligne, recherche temps reel Supabase.

## Publier sur GitHub Pages (gratuit, depuis le debut)
Voir docs/GITHUB_PAGES_GUIDE_DEBUT.md. Workflow automatique .github/workflows/deploy-web-github-pages.yml deja inclus.
