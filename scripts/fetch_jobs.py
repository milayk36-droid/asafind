import os
import re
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

def is_open_to_madagascar(region, title="", desc=""):
    r = (region or "").lower().strip()
    t = (title or "").lower()
    d = (desc[:800] or "").lower()
    combined = f"{r} | {t} | {d}"
    strict_blocks = [
        "usa only", "us only", "uk only", "canada only", "europe only", "eu only",
        "australia only", "us-only", "asia only", "latin america only", "latam only",
        "oceania only", "americas only", "north america only",
        "must reside in", "residing in the us", "residing in canada", "located in singapore",
        "based in the uk", "based in canada", "based in brazil", "based in india",
        "based in colombia", "based in bulgaria", "based in japan", "valid eu passport",
        "authorized to work in the united states", "us citizen", "japanese citizen",
        "must be based in", "must live in", "must be located in",
    ]
    if any(b in combined for b in strict_blocks):
        return False
    if not r:
        return True
    allowed = ["worldwide", "anywhere", "global", "africa", "madagascar", "emea", "remote", "international", "all", "everywhere"]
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
            if default_mode == "Télétravail":
                region = clean(item.findtext("region") or "")
                if not is_open_to_madagascar(region, raw_title, desc):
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

def fetch_remotive():
    jobs = []
    try:
        r = requests.get("https://remotive.com/api/remote-jobs", timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        for item in r.json().get("jobs", []):
            region = item.get("candidate_required_location", "")
            title = clean(item.get("title", ""))
            desc = clean(item.get("description", ""))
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
        for item in data[1:61]:
            if not isinstance(item, dict):
                continue
            region = item.get("location", "")
            title = clean(item.get("position", ""))
            desc = clean(item.get("description", ""))
            if not is_open_to_madagascar(region, title, desc):
                continue
            link = (item.get("url") or "").strip()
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
        r = requests.get("https://www.arbeitnow.com/api/job-board-api", timeout=25, headers=HEADERS_HTTP)
        r.raise_for_status()
        for item in r.json().get("data", [])[:50]:
            title = clean(item.get("title", ""))
            link = (item.get("url") or "").strip()
            company = clean(item.get("company_name", "Entreprise Remote"))
            desc = clean(item.get("description", ""))
            remote = item.get("remote", False)
            if not title or not link or not remote:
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
