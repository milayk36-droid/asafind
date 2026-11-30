# AsaFind Web - Version installable comme une appli mobile (PWA)
## C'est quoi ?
Meme code Flutter, compile en Web. L'utilisateur ouvre le lien, puis "Ajouter a l'ecran d'accueil" -> l'app s'installe comme une APK, avec icone, plein ecran, sans Play Store.
Fonctionnalites Web : recherche, filtres, favoris (local), sources externes, ajouter offre, connexion Supabase, notifications (limitees navigateur).
Limites Web vs APK : pas de notifications push natives avancees, pas d'acces fichiers systeme, connexion internet obligatoire.

## Ce qu'il faut ajouter AVANT TOUT (avant de publier Web)
1. Supabase PROD : URL + ANON_KEY dans .env (jamais SERVICE_ROLE)
2. Icones PWA : web/icons/Icon-192.png + Icon-512.png + favicon.png (logo AsaFind, fond teal #0F766E)
3. Domaine + HTTPS obligatoire (PWA exige HTTPS) : Netlify / Vercel / GitHub Pages / Codemagic
4. Politique de confidentialite publiee + lien dans l'app
5. Tester sur mobile : Chrome Android > Menu > Ajouter a l'ecran d'accueil ; iPhone Safari > Partager > Sur l'ecran d'accueil
6. Tester : recherche, favori, connexion, ajouter offre, liens externes

## Compiler Web sans rien installer (Codemagic)
1. Pousser ce code sur GitHub
2. Codemagic > Workflow "AsaFind Web PWA" > Start build
3. Telecharger build/web/ > Deployer sur Netlify (drag & drop du dossier build/web) ou Vercel.
URL finale : https://asafind.netlify.app (exemple)

## Compiler en local
flutter build web --release
# Dossier : build/web/ -> heberger ce dossier
# Tester : flutter run -d chrome

## Checklist avant publication Web
- [ ] .env PROD
- [ ] Icones 192 + 512 remplacees
- [ ] HTTPS actif
- [ ] Politique de confidentialite en ligne
- [ ] Test Ajouter a l'ecran d'accueil Android + iPhone
- [ ] Test recherche + favori + connexion
