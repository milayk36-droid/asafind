# AVANT TOUT - Ce qu'il faut ajouter / verifier avant de publier AsaFind
## 1. Backend (obligatoire)
- [ ] Projet Supabase PROD cree
- [ ] Migrations 01 + 02 + 03 + 04 appliquees
- [ ] Edge Functions deployees : search-jobs v2, sync-reliefweb, verify-security-answer, register-with-security-question, check-new-jobs
- [ ] .env PROD : SUPABASE_URL + SUPABASE_ANON_KEY (jamais SERVICE_ROLE dans l'app)

## 2. Contenu / Sources (obligatoire pour avoir des offres)
- [ ] Lancer sync-reliefweb (1ere sync)
- [ ] Ajouter 10-20 offres manuellement (Facebook / LinkedIn / Emploi.mg) via "Ajouter une offre" + valider (status active)
- [ ] Verifier chaque offre a un lien original valide

## 3. Design / Branding
- [ ] Logo AsaFind final (192 + 512 + favicon)
- [ ] Couleurs + nom verifies
- [ ] Captures d'ecran FR

## 4. Legal
- [ ] Politique de confidentialite publiee (docs/PRIVACY_POLICY.md -> URL publique)
- [ ] Email contact reel (remplacer contact@asafind.mg)
- [ ] CGU

## 5. Comptes publication
- [ ] Android : Google Play Console (25$ une fois) OU APK direct / Web PWA (gratuit)
- [ ] iPhone : Apple Developer (99$/an) si IPA/TestFlight
- [ ] Web : Netlify / Vercel (gratuit) + domaine HTTPS

## 6. Tests
- [ ] flutter analyze, flutter test
- [ ] Parcours 10 tests (voir docs/TESTS_GUIDE.md)
- [ ] Test sur vrai telephone Android + iPhone
