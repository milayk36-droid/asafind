# Phase 15 - Correction Expert (audit complet)
## Bugs trouves et corriges
1. CRITIQUE - lib/app/app.dart : import 'app/router.dart' -> 'router.dart'. L'ancien chemin lib/app/app/router.dart n'existait pas -> compilation impossible.
2. CRITIQUE - pubspec.yaml : assets declares inexistants (assets/images/, assets/icons/, .env, fonts Inter-*.ttf manquants) -> flutter build echoue. Corrige : assets reels crees + fonts retirees + .env.example.
3. CRITIQUE - web/index.html : manque <base href="$FLUTTER_BASE_HREF"> -> erreur GitHub Actions deja vue. Corrige.
4. DOUBLONS - 48 fichiers *_1.* supprimes (pubspec_1.yaml, main_1.dart, etc.) -> confusion + risque de double definition.
5. Workflow - reecrit proprement avec environment multiligne (pas de { }).
6. .gitignore - .env ignore, .env.example conserve.
## A faire sur GitHub (terminal)
cd /home/safidy/Downloads/AsaFind/
# Remplacer tout le contenu local par ce ZIP propre, puis :
git add -A
git commit -m "fix expert: imports, assets, base href, doublons"
git push origin main
# Le workflow se relance tout seul, doit passer vert.
