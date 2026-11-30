# Checklist Publication AsaFind - Phase 10
## Avant publication
- [ ] flutter analyze -> 0 erreur
- [ ] flutter test -> tous verts
- [ ] .env PROD rempli (Supabase URL + ANON_KEY) - JAMAIS service_role dans l'app
- [ ] Supabase : migrations 01+02+03 appliquees, RLS actif, Edge Functions deployees (search-jobs v2, sync-reliefweb, verify-security-answer, register-with-security-question, check-new-jobs)
- [ ] Politique de confidentialite publiee (voir docs/PRIVACY_POLICY.md) + URL dans Play Console / App Store Connect
- [ ] Captures d'ecran FR + EN (Accueil, Recherche, Detail, Favoris, Profil)
- [ ] Icone 512x512 + feature graphic 1024x500 (Play) + icones iOS (App Store)
- [ ] Description FR/EN, mots-cles, categorie Business / Emploi
## Android (Google Play)
1. flutter build appbundle --release
2. Play Console > Creer app > Upload AAB > Remplir fiche > Politique > Contenu (pas de contenu sensible) > Publier (revision 1-7 jours)
3. Signing : Play App Signing active, keystore sauvegarde hors repo
## iOS (App Store)
1. Xcode > Signing & Capabilities > Team + Bundle ID com.asafind.app
2. flutter build ipa --release (ou Archive Xcode)
3. Transporter / Xcode Organizer > Upload > App Store Connect > Soumettre (revision 1-3 jours)
## Apres publication
- [ ] Tester l'app telechargee (recherche, favori, connexion)
- [ ] Surveiller Supabase Dashboard (erreurs Edge Functions, sync_logs)
- [ ] Repondre aux avis sous 48h
