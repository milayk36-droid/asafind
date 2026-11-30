# Phase 10 - Guide Tests
## Tests unitaires
flutter test test/unit/search_filter_test.dart
flutter test test/unit/job_repository_test.dart
## Tests widgets
flutter test test/widget/
## Analyse statique
flutter analyze
## Tests manuels (parcours critiques)
1. Recherche : mot-cle, ville, contrat, mode, tri, pagination, vide -> EmptyState
2. Detail offre : ouvrir, favori, lien original externe
3. Auth : inscription, connexion pseudo/email, mot de passe oublie, deconnexion, suppression compte
4. Favoris : invite (persiste), connecte (Supabase), migration au login, swipe supprimer
5. Notifications : alerte -> check-new-jobs -> notification -> ouvrir offre
6. Sources : raccourcis externes, sync ReliefWeb -> jobs + sync_logs
## Build
flutter build apk --release
flutter build appbundle --release
flutter build ipa --release (macOS + Xcode)
