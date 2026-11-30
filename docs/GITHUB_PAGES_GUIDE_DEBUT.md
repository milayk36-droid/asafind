# GitHub Pages - Guide depuis le DEBUT (0 connaissance)
## Etape 0 : Creer un compte GitHub (2 min)
1. Aller sur github.com
2. Sign up > Email + Mot de passe + Nom d'utilisateur (ex: aina-mg) > Verifier email
3. C'est gratuit.

## Etape 1 : Creer le depot AsaFind (1 min)
1. Sur GitHub, cliquer + (en haut a droite) > New repository
2. Repository name : AsaFind
3. Public (obligatoire pour GitHub Pages gratuit) ou Private si tu as GitHub Pro
4. Cocher "Add a README file"
5. Cliquer Create repository

## Etape 2 : Uploader le ZIP AsaFind (5 min)
1. Sur ton ordinateur, extraire AsaFind_Phase_14_GitHubPages.zip -> tu as un dossier AsaFind
2. Sur GitHub, dans ton repo AsaFind > Add file > Upload files
3. Glisser TOUS les fichiers du dossier AsaFind (pas le dossier lui-meme, son contenu)
4. Attendre upload > Commit changes (bouton vert)
ASTUCE : Si upload trop lourd, utilise GitHub Desktop (gratuit) ou demande-moi une version allegee.

## Etape 3 : Activer GitHub Pages (1 min)
1. Dans ton repo > Settings (en haut) > Pages (menu a gauche)
2. Build and deployment > Source : GitHub Actions
3. Sauvegarder. C'est tout, pas besoin de choisir une branche.

## Etape 4 : Lancer la publication automatique (2 min)
1. Dans ton repo > Actions (en haut) > Tu vois "Deployer AsaFind Web sur GitHub Pages"
2. Cliquer Run workflow > Run workflow (bouton vert)
3. Attendre 3-5 min. Le rond devient vert = reussi.
4. Aller dans Settings > Pages > Ton lien apparait :
   https://TON-NOM.github.io/AsaFind/
   Exemple : https://aina-mg.github.io/AsaFind/

## Etape 5 : Tester
1. Ouvrir le lien sur ton telephone
2. Chrome Android > Menu > Ajouter a l'ecran d'accueil -> AsaFind s'installe comme une appli
3. iPhone Safari > Partager > Sur l'ecran d'accueil

## Si ca ne marche pas
- Erreur rouge dans Actions : cliquer dessus, copier l'erreur, envoie-la moi.
- Page blanche : verifier que le workflow a bien fini en vert, attendre 2 min, vider cache navigateur.
- Pas de lien : verifier que le repo est Public et que Pages Source = GitHub Actions.

## Important
- Chaque fois que tu modifies le code et que tu l'uploades sur GitHub, le site se republie tout seul.
- Ne jamais uploader .env avec de vraies cles. Pour la PROD, mettre SUPABASE_URL et ANON_KEY dans GitHub > Settings > Secrets, ou laisser en mode demo au debut.
