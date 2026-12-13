ASAFind - BOT STAGES - v1 - MODE B AUTO TOTAL
===========================================
Fichier : scripts/plugins/discover_stages.py

BUT : trouver des STAGES automatiquement, comme les emplois.

COMMENT IL MARCHE :
1. Il appelle ReliefWeb API :
   - Jobs avec "Madagascar stage intern" (50 dernieres),
   - + Training (formations / stages de formation, 50 dernieres).
2. Il ne garde QUE les offres qui parlent vraiment de stage :
   stage / stagiaire / intern / internship / apprenti / alternance / trainee.
3. Il extrait les organisations qui proposent ces stages.
4. Pour chaque nouvelle organisation :
   - site officiel repond vraiment ?
   - site a un RSS / Sitemap ?
   - offre arnaque ? -> BLOQUE.
5. Si OK -> ajout DIRECT dans sources_stages.json, statut="non_verifie" (MODE B).
   Flutter DOIT afficher "Source non verifiee" en ROUGE.

CE QUE LE BOT NE FAIT PAS :
- Il n'invente AUCUN stage.
- Il ne dit JAMAIS "stage garanti".
- Il ne scrape PAS Facebook / LinkedIn / TikTok / Indeed.

TEST EXACT :
  python scripts/plugins/discover_stages.py
Attendu : "Offres Jobs lues : X", "Offres Training lues : Y",
"Organisations qui proposent des stages : Z",
"AJOUTE AUTO (non_verifie) : https://...",
fichier scripts/sources_stages.json mis a jour.

DANS FLUTTER :
- Categorie = "Stage" (deja dans base.py v5 : detect_category -> "Stage").
- Filtre "Stages" dans l'app = category == "Stage".
- Badge rouge si source_statut == "non_verifie".

POUR LE RENDRE AUTOMATIQUE CHAQUE SEMAINE :
Dans .github/workflows/fetch_jobs.yml, ajoute avant la collecte :
  - name: Decouverte stages
    run: python scripts/plugins/discover_stages.py

TU AS MAINTENANT 3 BOTS :
1. Bot Emplois (discover.py) -> sources.json
2. Bot Petits Gains (discover_petits_gains.py) -> sources_petits_gains.json
3. Bot Stages (discover_stages.py) -> sources_stages.json
Tous en MODE B : auto total, statut non_verifie, badge rouge obligatoire.
