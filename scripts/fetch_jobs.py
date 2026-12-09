import os
import re
import requests
import xml.etree.ElementTree as ET

SUPABASE_URL = os.environ.get("SUPABASE_URL", "").rstrip("/")
SERVICE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")

RSS_FEEDS = [
    "https://reliefweb.int/jobs/rss.xml?search=Madagascar",
    "https://reliefweb.int/jobs/rss.xml?search=Antananarivo",
]

def clean(text):
    if not text:
        return ""
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text[:2000]

def extract_company(desc_clean, title):
    # Cherche "Organization: Nom" dans le texte nettoyé
    m = re.search(
        r"Organization\s*:\s*(.+?)(?=\s+(?:Country|Countries|City|Closing|Source|Type|Career|Theme)\s*:|$)",
        desc_clean,
        re.IGNORECASE,
    )
    if m:
        name = m.group(1).strip(" -–:,;")
        if len(name) > 2 and name.lower() != "reliefweb":
            return name[:150]
    if " - " in title:
        return title.split(" - ")[-1].strip()[:150]
    return "ONG / Entreprise"

def extract_location(desc_clean):
    for city in ["Antananarivo", "Antsirabe", "Fianarantsoa", "Toamasina", "Mahajanga", "Toliara", "Antsiranana", "Madagascar"]:
        if city.lower() in desc_clean.lower():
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
            if not title or not link or "example.com" in link:
                continue
            jobs.append({
                "title": title[:200],
                "company": extract_company(desc, title),
                "location": extract_location(desc),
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
    headers = {
        "apikey": SERVICE_KEY,
        "Authorization": f"Bearer {SERVICE_KEY}",
        "Content-Type": "application/json",
        "Prefer": "resolution=ignore-duplicates",
    }
    ok = 0
    for j in jobs:
        r = requests.post(f"{SUPABASE_URL}/rest/v1/jobs", json=j, headers=headers, timeout=20)
        if r.status_code in (200, 201, 409):
            ok += 1
    return ok

if __name__ == "__main__":
    all_jobs = []
    for f in RSS_FEEDS:
        all_jobs.extend(fetch_rss(f))
    seen = set()
    unique = []
    for j in all_jobs:
        if j["apply_url"] not in seen:
            seen.add(j["apply_url"])
            unique.append(j)
    print(f"{len(unique)} offres uniques")
    print(f"{insert_jobs(unique)} traitees")
