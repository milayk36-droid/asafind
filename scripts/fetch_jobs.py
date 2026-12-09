import os
import re
import requests
import xml.etree.ElementTree as ET

SUPABASE_URL = os.environ.get("SUPABASE_URL", "").rstrip("/")
SERVICE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")

# Sources RSS publiques autorisees - Madagascar
RSS_FEEDS = [
    "https://reliefweb.int/jobs/rss.xml?search=Madagascar",
    "https://reliefweb.int/jobs/rss.xml?search=Antananarivo",
    "https://reliefweb.int/jobs/rss.xml?search=Madagascar&advanced-search=(S264)",
]

def clean(text):
    if not text:
        return ""
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text[:2000]

def get_text(item, names):
    for n in names:
        for child in item:
            tag = child.tag.lower()
            if tag.endswith(n.lower()):
                if child.text and child.text.strip():
                    return clean(child.text)
    return ""

def extract_company(item, title, desc):
    # 1. Essaie dc:creator, author, source dans le RSS
    company = get_text(item, ["creator", "author", "source", "publisher"])
    if company and company.lower() not in ["reliefweb", "reliefweb.int"]:
        return company[:150]
    # 2. Essaie dans le titre : "Titre - Organisation" ou "Titre (Organisation)"
    m = re.search(r"\(([^)]+)\)\s*$", title)
    if m:
        return m.group(1).strip()[:150]
    if " - " in title:
        parts = title.split(" - ")
        if len(parts) >= 2:
            return parts[-1].strip()[:150]
    # 3. Essaie dans la description : "Organization: XXX"
    m2 = re.search(r"(?:Organization|Organisation|Agency)\s*:\s*([^\n,;]+)", desc, re.IGNORECASE)
    if m2:
        return m2.group(1).strip()[:150]
    return "ONG / Entreprise"

def extract_location(desc, title):
    for city in ["Antananarivo", "Antsirabe", "Fianarantsoa", "Toamasina", "Mahajanga", "Toliara", "Antsiranana", "Madagascar"]:
        if city.lower() in (desc + " " + title).lower():
            return city
    return "Madagascar"

def fetch_rss(url):
    try:
        r = requests.get(url, timeout=30, headers={"User-Agent": "AsaFindBot/1.0"})
        r.raise_for_status()
        root = ET.fromstring(r.content)
        jobs = []
        for item in root.iter("item"):
            title = clean(item.findtext("title"))
            link = (item.findtext("link") or "").strip()
            desc = clean(item.findtext("description"))
            if not title or not link:
                continue
            if "example.com" in link:
                continue
            company = extract_company(item, title, desc)
            location = extract_location(desc, title)
            # Nettoie le titre : enleve " - Organisation" a la fin si present
            clean_title = re.sub(r"\s*[-–]\s*[^-]+$", "", title).strip()
            if not clean_title:
                clean_title = title
            jobs.append({
                "title": clean_title[:200],
                "company": company,
                "location": location,
                "category": "Emploi",
                "employment_type": "CDI",
                "work_mode": "Sur place",
                "description": desc,
                "apply_url": link,
                "source": "ReliefWeb",
                "is_active": True,
            })
        return jobs
    except Exception as e:
        print(f"RSS erreur {url}: {e}")
        return []

def insert_jobs(jobs):
    if not SUPABASE_URL or not SERVICE_KEY:
        print("Secrets manquants")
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
                print(f"Insert erreur {r.status_code}: {r.text[:200]}")
        except Exception as e:
            print(f"Insert exception: {e}")
    return ok

if __name__ == "__main__":
    all_jobs = []
    for feed in RSS_FEEDS:
        print(f"Lecture {feed}")
        all_jobs.extend(fetch_rss(feed))
    # Enleve les doublons par apply_url
    seen = set()
    unique = []
    for j in all_jobs:
        if j["apply_url"] not in seen:
            seen.add(j["apply_url"])
            unique.append(j)
    print(f"{len(unique)} offres uniques trouvees")
    inserted = insert_jobs(unique)
    print(f"{inserted} offres traitees")
