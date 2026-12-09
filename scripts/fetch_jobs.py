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

def extract_company(desc_raw, title):
    # 1. Le plus fiable pour ReliefWeb : "Organization: SEED Madagascar"
    m = re.search(r"Organization\s*:\s*([^\n\r]+?)(?:\s+Country:|\s+City:|\s+Closing|\s+Source:|$)", desc_raw, re.IGNORECASE)
    if m:
        name = m.group(1).strip()
        name = re.sub(r"\s+", " ", name)
        if len(name) > 3 and name.lower() != "reliefweb":
            return name[:150]
    # 2. "Titre - Organisation"
    if " - " in title:
        return title.split(" - ")[-1].strip()[:150]
    return "ONG / Entreprise"

def extract_location(desc):
    for city in ["Antananarivo", "Antsirabe", "Fianarantsoa", "Toamasina", "Mahajanga", "Toliara", "Antsiranana", "Madagascar"]:
        if city.lower() in desc.lower():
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
            desc_raw = item.findtext("description") or ""
            if not title or not link:
                continue
            if "example.com" in link:
                continue
            jobs.append({
                "title": title[:200],
                "company": extract_company(desc_raw, title),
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
    headers = {"apikey": SERVICE_KEY, "Authorization": f"Bearer {SERVICE_KEY}", "Content-Type": "application/json", "Prefer": "resolution=ignore-duplicates"}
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
