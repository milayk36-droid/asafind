"""
AsaFind - BOT STAGES - DECOUVERTE AUTOMATIQUE - v1 - MODE B AUTO TOTAL
Fichier : scripts/plugins/discover_stages.py

BUT : trouver automatiquement des STAGES, comme pour les emplois.
Meme principe que le bot Emplois, mais pour les stages.

PRINCIPE HONNETE :
  1. On appelle ReliefWeb API :
     - Jobs avec mot "stage / intern / internship / stagiaire"
     - + Training (formations / stages de formation) - ReliefWeb a un endpoint Training.
  2. On extrait les ORGANISATIONS qui proposent ces stages.
  3. Pour chaque nouvelle organisation :
     - site officiel repond vraiment ?
     - site a un RSS / Sitemap ?
     - offre contient une arnaque ? -> BLOQUE.
  4. Si OK -> ajout DIRECT dans sources_stages.json, statut="non_verifie" (MODE B).
     Flutter DOIT afficher "Source non verifiee" en ROUGE.

CE QUE LE BOT NE FAIT PAS :
- Il n'invente AUCUN stage.
- Il ne scrape PAS Facebook / LinkedIn / TikTok / Indeed.
- Il ne dit JAMAIS "stage garanti". Un stage = une offre, avec date limite, a verifier.

UTILISATION :
  python scripts/plugins/discover_stages.py
"""
import json
import os
import re
import time
import requests

try:
    from base import is_scam_like, clean, HEADERS_HTTP
except ImportError:
    import sys
    sys.path.insert(0, os.path.dirname(__file__))
    from base import is_scam_like, clean, HEADERS_HTTP

RELIEFWEB_JOBS_API = "https://api.reliefweb.int/v1/jobs"
RELIEFWEB_TRAINING_API = "https://api.reliefweb.int/v1/training"
BASE_DIR = os.path.dirname(os.path.dirname(__file__))
OUTPUT_FILE = os.path.join(BASE_DIR, "sources_stages.json")

STAGE_KEYWORDS = ["stage", "stagiaire", "intern", "internship", "apprenti", "alternance", "trainee"]

def fetch_reliefweb(url, query_value, limit=50):
    payload = {
        "appname": "AsaFind",
        "query": {"value": query_value},
        "filter": {"field": "country.name", "value": "Madagascar"},
        "fields": {"include": ["title", "source", "url", "date.created", "country"]},
        "sort": ["date.created:desc"],
        "limit": limit,
    }
    try:
        r = requests.post(url, json=payload, headers=HEADERS_HTTP, timeout=30)
        if r.status_code != 200:
            print(f"ReliefWeb echoue {r.status_code} : {url} : {r.text[:200]}")
            return []
        return r.json().get("data", [])
    except Exception as e:
        print(f"ReliefWeb erreur : {e}")
        return []

def is_stage_offer(title, desc=""):
    t = f"{title} {desc}".lower()
    return any(k in t for k in STAGE_KEYWORDS)

def extract_stage_orgs(jobs):
    orgs = {}
    for job in jobs:
        fields = job.get("fields", {})
        title = fields.get("title", "")
        url = fields.get("url", "")
        # On ne garde que les offres qui parlent vraiment de stage
        if not is_stage_offer(title):
            continue
        is_scam, reason = is_scam_like(title, "")
        if is_scam:
            print(f"Stage ignore (arnaque) : {title[:60]} ({reason})")
            continue
        for s in fields.get("source", []):
            name = (s.get("name") or "").strip()
            if len(name) < 2:
                continue
            if name not in orgs:
                orgs[name] = {"name": name, "exemple_stage": title[:120], "exemple_url": url}
    return orgs

def guess_official_site(org_name):
    slug = re.sub(r"[^a-z0-9]+", "", org_name.lower())
    return [f"https://www.{slug}.org", f"https://www.{slug}.com", f"https://{slug}.org"]

def check_site_has_feed(site_url):
    candidates = [
        site_url.rstrip("/") + "/rss.xml",
        site_url.rstrip("/") + "/feed",
        site_url.rstrip("/") + "/rss",
        site_url.rstrip("/") + "/sitemap.xml",
        site_url.rstrip("/") + "/jobs/rss",
        site_url.rstrip("/") + "/careers/rss",
        site_url.rstrip("/") + "/stages/rss",
    ]
    for feed_url in candidates:
        try:
            r = requests.get(feed_url, headers=HEADERS_HTTP, timeout=15)
            if r.status_code == 200 and len(r.text) > 500:
                low = r.text.lower()
                if "<rss" in low or "<feed" in low or "urlset" in low or "<channel" in low:
                    return True, feed_url
        except Exception:
            continue
        time.sleep(0.5)
    return False, ""

def validate_stage_source_auto(org_name, exemple):
    if org_name.lower() in ("reliefweb", "unknown", "test", "example"):
        return None
    site_ok = None
    for site in guess_official_site(org_name):
        try:
            r = requests.get(site, headers=HEADERS_HTTP, timeout=15)
            if r.status_code == 200 and len(r.text) > 1000:
                site_ok = site
                break
        except Exception:
            continue
        time.sleep(0.5)
    if not site_ok:
        print(f"  -> {org_name} : site officiel introuvable, mis de cote.")
        return None
    has_feed, feed_url = check_site_has_feed(site_ok)
    return {
        "name": org_name,
        "site": site_ok,
        "feed_url": feed_url if has_feed else "",
        "mode": "auto_rss" if has_feed else "manuel_clipper",
        "categorie": "Stage",
        "pays": "Madagascar",
        "verifie_le": time.strftime("%Y-%m-%d"),
        "exemple_stage": exemple.get("exemple_stage", ""),
        "exemple_url": exemple.get("exemple_url", ""),
        "statut": "non_verifie",
    }

def load_existing():
    if os.path.exists(OUTPUT_FILE):
        try:
            with open(OUTPUT_FILE, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception:
            return {"sources": []}
    return {"sources": []}

def main():
    print("=== AsaFind Bot Stages v1 - MODE B AUTO TOTAL ===")
    print("Regle : toute nouvelle source stage = statut non_verifie, badge rouge obligatoire dans Flutter.")
    existing = load_existing()
    known = {s.get("name", "").lower() for s in existing.get("sources", [])}
    print(f"Sources stages deja connues : {len(known)}")
    # 1. Jobs qui parlent de stage
    jobs = fetch_reliefweb(RELIEFWEB_JOBS_API, "Madagascar stage intern", limit=50)
    print(f"Offres Jobs lues : {len(jobs)}")
    # 2. Training (formations / stages de formation)
    trainings = fetch_reliefweb(RELIEFWEB_TRAINING_API, "Madagascar", limit=50)
    print(f"Offres Training lues : {len(trainings)}")
    all_items = jobs + trainings
    if not all_items:
        print("Aucune offre lue. On ne touche pas a sources_stages.json.")
        return
    orgs = extract_stage_orgs(all_items)
    print(f"Organisations qui proposent des stages : {len(orgs)}")
    ajoutees = 0
    for name, exemple in orgs.items():
        if name.lower() in known:
            continue
        print(f"Nouvelle organisation stage : {name} - {exemple.get('exemple_stage','')[:60]}")
        validated = validate_stage_source_auto(name, exemple)
        if validated:
            existing.setdefault("sources", []).append(validated)
            known.add(name.lower())
            ajoutees += 1
            print(f"  -> AJOUTE AUTO (non_verifie) : {validated['site']} | mode={validated['mode']}")
    if ajoutees:
        with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
            json.dump(existing, f, ensure_ascii=False, indent=2)
        print(f"{OUTPUT_FILE} mis a jour : +{ajoutees} source(s) stage non_verifiee(s).")
        print("RAPPEL : Flutter DOIT afficher 'Source non verifiee' en ROUGE.")
    else:
        print("Aucune nouvelle source stage ajoutee ce tour.")
    print("=== Fin ===")

if __name__ == "__main__":
    main()
