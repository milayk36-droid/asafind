import os
import re
import json
import requests
import xml.etree.ElementTree as ET

SUPABASE_URL = os.environ.get("SUPABASE_URL", "").rstrip("/")
SERVICE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")
HEADERS_HTTP = {
    "User-Agent": "AsaFindBot/2.1",
    "Accept": "application/json, application/xml, text/xml, */*",
}

RSS_FEEDS = [
    ("https://reliefweb.int/jobs/rss.xml?search=Madagascar", "ReliefWeb", "Sur place"),
    ("https://reliefweb.int/jobs/rss.xml?search=Antananarivo", "ReliefWeb", "Sur place"),
    ("https://reliefweb.int/jobs/rss.xml?search=Madagascar%20intern", "ReliefWeb", "Sur place"),
    ("https://reliefweb.int/jobs/rss.xml?search=Madagascar%20consultant", "ReliefWeb", "Sur place"),
    ("https://reliefweb.int/jobs/rss.xml?search=Madagascar%20volunteer", "ReliefWeb", "Sur place"),
    ("https://weworkremotely.com/categories/remote-programming-jobs.rss", "WeWorkRemotely", "Télétravail"),
    ("https://weworkremotely.com/categories/remote-customer-support-jobs.rss", "WeWorkRemotely", "Télétravail"),
    ("https://weworkremotely.com/categories/remote-design-jobs.rss", "WeWorkRemotely", "Télétravail"),
    ("https://weworkremotely.com/categories/remote-marketing-jobs.rss", "WeWorkRemotely", "Télétravail"),
]

def clean(text):
    if not text:
        return ""
    text = re.sub(r"<[^>]+>", " ", str(text))
    text = re.sub(r"\s+", " ", text).strip()
    return text[:2000]


SCAM_WORDS = [
    "depot obligatoire", "dépôt obligatoire", "pack vip", "frais d'inscription",
    "code mvola", "code orange money", "gain garanti", "gains garantis",
    "revenu garanti", "investis", "investir pour gagner", "depot pour activer",
    "dépôt pour activer", "payer pour travailler", "paiement pour debloquer",
    "paiement pour débloquer", "crypto obligatoire", "parrainage obligatoire",
]

def is_scam_text(title, desc):
    t = f"{title} {desc}".lower()
    return any(w in t for w in SCAM_WORDS)

def detect_category(title, desc=""):
    t = f"{title} {desc[:400]}".lower()
    if any(k in t for k in ["stage", "stagiaire", "intern ", "internship", "apprenti", "alternance"]):
        return "Stage"
    if any(k in t for k in ["freelance", "consultant", "consultance", "prestataire", "contractor", "per-word", "per minute"]):
        return "Freelance"
    if any(k in t for k in ["volontaire", "volontariat", "volunteer", "bénévole", "unv"]):
        return "Volontariat"
    return "Emploi"

def detect_employment_type(title, category):
    t = title.lower()
    if category == "Stage":
        return "Stage"
    if category == "Freelance":
        return "Freelance"
    if category == "Volontariat":
        return "Volontariat"
    if any(k in t for k in ["cdd", "temporaire", "fixed term", "part-time", "temps partiel", "contract"]):
        return "CDD"
    return "CDI"

def extract_company_and_title(desc_clean, raw_title, source_name):
    m = re.search(
        r"Organization\s*:\s*(.+?)(?=\s+(?:Country|Countries|City|Closing|Source|Type|Career|Theme)\s*:|$)",
        desc_clean,
        re.IGNORECASE,
    )
    if m:
        name = m.group(1).strip(" -–:,;")
        if len(name) > 2 and name.lower() != "reliefweb":
            return name[:150], raw_title[:200]
    if source_name == "WeWorkRemotely" and ": " in raw_title:
        parts = raw_title.split(": ", 1)
        if len(parts[0]) <= 60 and len(parts[1]) > 2:
            return parts[0].strip()[:150], parts[1].strip()[:200]
    if " - " in raw_title:
        parts = raw_title.rsplit(" - ", 1)
        if len(parts[1]) <= 60:
            return parts[1].strip()[:150], parts[0].strip()[:200]
    return source_name, raw_title[:200]

def extract_location(desc_clean):
    for city in ["Antananarivo", "Antsirabe", "Fianarantsoa", "Toamasina", "Mahajanga", "Toliara", "Antsiranana", "Nosy Be", "Tolagnaro"]:
        if city.lower() in desc_clean.lower():
            return city
    return "Madagascar"

def is_open_to_madagascar(region, title="", desc="", country=""):
    r = (region or "").lower().strip()
    c = (country or "").lower().strip()
    t = (title or "").lower()
    d = (desc[:1200] or "").lower()
    combined = f"{r} | {c} | {t} | {d}"
    # --- NOUVEAU : balise <country> de WeWorkRemotely ---
    # Si country est un pays precis et ce n'est pas Madagascar -> bloque.
    # Mais Worldwide / Anywhere / Africa / Global restent autorises.
    if c:
        if "madagascar" in c:
            pass  # OK, on continue les autres checks
        elif any(a in c for a in ["worldwide", "anywhere", "global", "africa", "international", "everywhere", "all countries"]):
            pass  # OK, pays ouvert
        elif any(a in c for a in ["united states", "usa", "canada", "united kingdom", "uk", "australia", "europe", "eu", "brazil", "india", "japan", "singapore", "germany", "france", "netherlands", "spain", "mexico", "colombia", "bulgaria"]):
            return False
        elif len(c) > 2 and c not in ("remote", "anywhere in the world"):
            # Un pays precis non liste ci-dessus (ex : "Kenya", "Nigeria") -> bloque par prudence, sauf si region dit worldwide+madagascar
            # On ne bloque pas tout de suite si region contient madagascar
            if "madagascar" not in r:
                return False
    strict_blocks = [
        "usa only", "us only", "uk only", "canada only", "europe only", "eu only",
        "australia only", "us-only", "asia only", "latin america only", "latam only",
        "oceania only", "americas only", "north america only", "africa only",
        "must reside in", "residing in the us", "residing in canada", "residing in mexico",
        "located in singapore", "located in the us", "based in the uk", "based in canada",
        "based in brazil", "based in india", "based in colombia", "based in bulgaria",
        "based in japan", "based in singapore", "based in australia", "valid eu passport",
        "authorized to work in the united states", "us citizen", "japanese citizen",
        "must be based in", "must live in", "must be located in",
        "open to remote across the us", "open to candidates residing in",
        "open to candidates based in", "only considering candidates who are currently based in",
        "remote in australia", "work permit from canada",
        "headquarters: remote - usa", "headquarters: usa - remote", "headquarters: remote, united states",
    ]
    if any(b in combined for b in strict_blocks):
        return False
    if not r:
        return True
    # CORRECTION : "emea" RETIRE - il laissait passer Europe / Moyen-Orient
    allowed = ["worldwide", "anywhere", "global", "africa", "madagascar", "remote", "international", "all", "everywhere"]
    return any(a in r for a in allowed)

def fetch_rss(url, source_name, default_mode):
    jobs = []
    try:
        r = requests.get(url, timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        root = ET.fromstring(r.content)
        for item in root.iter("item"):
            raw_title = clean(item.findtext("title"))
            link = (item.findtext("link") or "").strip()
            desc = clean(item.findtext("description"))
            if not raw_title or not link or "example.com" in link:
                continue
            if is_scam_text(raw_title, desc):
                continue
            if default_mode == "Télétravail":
                region = clean(item.findtext("region") or "")
                country = clean(item.findtext("country") or "")
                if not is_open_to_madagascar(region, raw_title, desc, country):
                    continue
            company, clean_title = extract_company_and_title(desc, raw_title, source_name)
            cat = detect_category(clean_title, desc)
            jobs.append({
                "title": clean_title,
                "company": company,
                "location": "Télétravail (Madagascar)" if default_mode == "Télétravail" else extract_location(desc),
                "category": cat,
                "employment_type": detect_employment_type(clean_title, cat),
                "work_mode": default_mode,
                "description": desc,
                "apply_url": link,
                "source": source_name,
                "is_active": True,
            })
    except Exception as e:
        print(f"RSS erreur {source_name}: {e}")
    return jobs

def load_discovered_sources():
    """NOUVEAU - Branchement Bot Stages (et Bot Emplois).
    Lit les fichiers ecrits par discover_stages.py / discover.py.
    - discover_stages.py ecrit dans scripts/sources_stages.json
    - Si le fichier n'existe pas, on retourne [] : l'ancien comportement est garde, rien ne casse.
    - On ne prend QUE les sources avec un feed_url (RSS) et un statut != rejete.
      Les sources sans RSS (mode manuel_clipper) sont ignorees ici, elles ne peuvent pas etre collectees automatiquement.
    Retourne une liste de (feed_url, nom_source, mode).
    """
    candidates = [
        os.path.join(os.path.dirname(__file__), "sources_stages.json"),
        os.path.join(os.path.dirname(__file__), "sources.json"),
        os.path.join(os.path.dirname(os.path.dirname(__file__)), "sources_stages.json"),
    ]
    found = []
    for path in candidates:
        if not os.path.exists(path):
            continue
        try:
            with open(path, "r", encoding="utf-8") as f:
                data = json.load(f)
            sources = data.get("sources", []) if isinstance(data, dict) else data
            for s in sources:
                if not isinstance(s, dict):
                    continue
                if (s.get("statut") or "").lower() == "rejete":
                    continue
                feed = (s.get("feed_url") or "").strip()
                if not feed:
                    continue
                if "example.com" in feed:
                    continue
                name = (s.get("name") or "Source decouverte").strip()[:150]
                # Mode : on respecte d'abord le champ "mode" du bot, sinon on devine
                raw_mode = (s.get("mode") or "").lower()
                if raw_mode in ("télétravail", "teletravail", "remote", "distant"):
                    mode = "Télétravail"
                elif raw_mode in ("sur place", "presentiel", "sur-place"):
                    mode = "Sur place"
                elif "remote" in feed.lower() or "teletravail" in name.lower() or "télétravail" in name.lower() or "remote" in name.lower():
                    mode = "Télétravail"
                else:
                    mode = "Sur place"
                found.append((feed, name, mode))
            print(f"Sources decouvertes lues depuis {path} : {len(sources)} sources, {len(found)} avec RSS")
        except Exception as e:
            print(f"Sources decouvertes illisibles {path} : {e}")
    # Dedoublonnage par feed_url
    seen = set()
    unique = []
    for item in found:
        if item[0] not in seen:
            seen.add(item[0])
            unique.append(item)
    return unique

def fetch_remotive():
    jobs = []
    try:
        r = requests.get("https://remotive.com/api/remote-jobs", timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        for item in r.json().get("jobs", []):
            region = item.get("candidate_required_location", "")
            title = clean(item.get("title", ""))
            desc = clean(item.get("description", ""))
            if is_scam_text(title, desc):
                continue
            if not is_open_to_madagascar(region, title, desc):
                continue
            link = (item.get("url") or "").strip()
            company = clean(item.get("company_name", "Entreprise Remote"))
            if not title or not link:
                continue
            cat = detect_category(title, desc)
            jobs.append({
                "title": title[:200],
                "company": company[:150],
                "location": f"Télétravail ({region[:40]})" if region else "Télétravail (Monde)",
                "category": cat,
                "employment_type": detect_employment_type(title, cat),
                "work_mode": "Télétravail",
                "description": desc,
                "apply_url": link,
                "source": "Remotive",
                "is_active": True,
            })
    except Exception as e:
        print(f"Remotive erreur: {e}")
    return jobs

def fetch_jobicy():
    jobs = []
    try:
        r = requests.get("https://jobicy.com/api/v2/remote-jobs", timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        for item in r.json().get("jobs", []):
            region = item.get("jobGeo", "")
            title = clean(item.get("jobTitle", ""))
            desc = clean(item.get("jobDescription", ""))
            if is_scam_text(title, desc):
                continue
            if not is_open_to_madagascar(region, title, desc):
                continue
            link = (item.get("url") or "").strip()
            company = clean(item.get("companyName", "Entreprise Remote"))
            if not title or not link:
                continue
            cat = detect_category(title, desc)
            jobs.append({
                "title": title[:200],
                "company": company[:150],
                "location": f"Télétravail ({region[:40]})" if region else "Télétravail (Monde)",
                "category": cat,
                "employment_type": detect_employment_type(title, cat),
                "work_mode": "Télétravail",
                "description": desc,
                "apply_url": link,
                "source": "Jobicy",
                "is_active": True,
            })
    except Exception as e:
        print(f"Jobicy erreur: {e}")
    return jobs

def fetch_remoteok():
    jobs = []
    try:
        r = requests.get("https://remoteok.com/api", timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        data = r.json()
        # CORRECTION : si l'API renvoie un dict (erreur) ou une liste vide, on arrete proprement
        if not isinstance(data, list) or len(data) == 0:
            print("RemoteOK : reponse inattendue (pas une liste)")
            return []
        # La position 0 est souvent un en-tete legal, on la saute seulement si elle en a l'air
        items = data[1:61] if isinstance(data[0], dict) and ("legal" in str(data[0]).lower() or "terms" in str(data[0]).lower() or len(data[0]) <= 2) else data[:60]
        for item in items:
            if not isinstance(item, dict):
                continue
            region = item.get("location", "")
            title = clean(item.get("position", ""))
            desc = clean(item.get("description", ""))
            if not is_open_to_madagascar(region, title, desc):
                continue
            if is_scam_text(title, desc):
                continue
            link = (item.get("url") or "").strip()
            # Normalisation URL relative : /remote-jobs/xxx -> https://remoteok.com/remote-jobs/xxx
            if link.startswith("/"):
                link = "https://remoteok.com" + link
            company = clean(item.get("company", "Entreprise Remote"))
            if not title or not link:
                continue
            cat = detect_category(title, desc)
            jobs.append({
                "title": title[:200],
                "company": company[:150],
                "location": "Télétravail (Monde)",
                "category": cat,
                "employment_type": detect_employment_type(title, cat),
                "work_mode": "Télétravail",
                "description": desc,
                "apply_url": link,
                "source": "RemoteOK",
                "is_active": True,
            })
    except Exception as e:
        print(f"RemoteOK erreur: {e}")
    return jobs

def fetch_arbeitnow():
    jobs = []
    try:
        # URL CORRECTE : api officielle, pas https://arbeitnow.com tout seul
        r = requests.get("https://www.arbeitnow.com/api/job-board-api", timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        for item in r.json().get("data", [])[:50]:
            title = clean(item.get("title", ""))
            link = (item.get("url") or "").strip()
            company = clean(item.get("company_name", "Entreprise Remote"))
            desc = clean(item.get("description", ""))
            region = clean(item.get("location", ""))
            remote = item.get("remote", False)
            if not title or not link or not remote:
                continue
            # NOUVEAU : filtre geo, comme les autres sources Teletravail
            if not is_open_to_madagascar(region, title, desc):
                continue
            if is_scam_text(title, desc):
                continue
            cat = detect_category(title, desc)
            jobs.append({
                "title": title[:200],
                "company": company[:150],
                "location": "Télétravail (Monde)",
                "category": cat,
                "employment_type": detect_employment_type(title, cat),
                "work_mode": "Télétravail",
                "description": desc,
                "apply_url": link,
                "source": "Arbeitnow",
                "is_active": True,
            })
    except Exception as e:
        print(f"Arbeitnow erreur: {e}")
    return jobs

def insert_jobs(jobs):
    if not SUPABASE_URL or not SERVICE_KEY:
        print("Secrets manquants : SUPABASE_URL ou SUPABASE_SERVICE_ROLE_KEY")
        return 0
    headers = {
        "apikey": SERVICE_KEY,
        "Authorization": f"Bearer {SERVICE_KEY}",
        "Content-Type": "application/json",
        "Prefer": "resolution=ignore-duplicates",
    }
    ok = 0
    for j in jobs:
        try:
            r = requests.post(f"{SUPABASE_URL}/rest/v1/jobs", json=j, headers=headers, timeout=20)
            if r.status_code in (200, 201, 409):
                ok += 1
            else:
                print(f"Insert erreur {r.status_code}: {r.text[:150]}")
        except Exception as e:
            print(f"Insert exception: {e}")
    return ok

if __name__ == "__main__":
    all_jobs = []
    for url, src, mode in RSS_FEEDS:
        print(f"Lecture RSS {src}: {url}")
        all_jobs.extend(fetch_rss(url, src, mode))
    # NOUVEAU : sources decouvertes par les bots (stages + emplois)
    discovered = load_discovered_sources()
    for url, src, mode in discovered:
        print(f"Lecture RSS decouverte {src}: {url}")
        all_jobs.extend(fetch_rss(url, src, mode))
    for name, fn in [
        ("Remotive", fetch_remotive),
        ("Jobicy", fetch_jobicy),
        ("RemoteOK", fetch_remoteok),
        ("Arbeitnow", fetch_arbeitnow),
    ]:
        print(f"Lecture API {name}...")
        all_jobs.extend(fn())
    seen = set()
    unique = []
    for j in all_jobs:
        if j["apply_url"] not in seen:
            seen.add(j["apply_url"])
            unique.append(j)
    print(f"Total : {len(unique)} offres uniques collectees")
    inserted = insert_jobs(unique)
    print(f"Termine : {inserted} offres traitees dans Supabase")
