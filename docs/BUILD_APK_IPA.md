# Build APK (Android) et IPA (iPhone) - IMPORTANT
Le ZIP contient le CODE SOURCE COMPLET, pas un APK/IPA deja compile.
Pourquoi ? Un APK signe + un IPA Apple necessitent : Flutter SDK + Android SDK + keystore (Android) et macOS + Xcode + compte Apple Developer (iPhone). Impossible de les generer de facon fiable dans ce chat.

## Android - APK installable normalement
1. Installer Flutter : https://docs.flutter.dev/get-started/install
2. Dans le dossier AsaFind :
   flutter pub get
   flutter build apk --release
3. Fichier : build/app/outputs/flutter-apk/app-release.apk
4. Envoyer sur le telephone (WhatsApp, USB, Drive) -> Ouvrir -> Installer -> Autoriser "Sources inconnues" si demande.
Pour Play Store : flutter build appbundle --release (fichier .aab)

## iPhone - IPA
1. Il FAUT un Mac + Xcode + compte Apple Developer (99$/an pour publier, gratuit pour tester sur son propre iPhone).
2. Sur Mac :
   flutter pub get
   flutter build ipa --release
   ou ouvrir ios/Runner.xcworkspace dans Xcode -> Archive -> Distribute.
3. Installer via TestFlight (recommande) ou Xcode sur iPhone branche.
Il n'existe PAS d'APK pour iPhone : Android = APK/AAB, iPhone = IPA/TestFlight. Ce sont 2 fichiers differents.

## Checklist avant build
- .env PROD rempli (SUPABASE_URL + ANON_KEY)
- flutter analyze sans erreur
- flutter test
