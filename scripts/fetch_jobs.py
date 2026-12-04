import os
import re
import requests
import xml.etree.ElementTree as ET

SUPABASE_URL = os.environ.get("SUPABASE_URL", "").rstrip("/")
SERVICE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")

# Sources avec RSS public autorise
# LinkedIn / 【entity-Facebook¦canonical_name=Facebook】 / Google Jobs n'ont pas de RSS public, on ne les scrape pas
RSS_FEEDS = [
    "https://reliefweb.int/jobs/rss.xml?search=Madagascar",
    # Ajoute ici tes flux RSS autorises, un par ligne :
    # "https://example.com/jobs/rss.xml",
]

def clean(text):
    if not text:
        return ""
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text[:2000]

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
            jobs.append({
                "title": title[:200],
                "company": "Source RSS",
                "location": "Madagascar",
                "category": "Emploi",
                "employment_type": "CDI",
                "work_mode": "Sur place",
                "description": desc,
                "apply_url": link,
                "source": "RSS",
                "is_active": True,
            })
        return jobs
    except Exception as e:
        print(f"RSS erreur {url}: {e}")
        return []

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
                print(f"Insert erreur {r.status_code}: {r.text[:200]}")
        except Exception as e:
            print(f"Insert exception: {e}")
    return ok

if __name__ == "__main__":
    all_jobs = []
    for feed in RSS_FEEDS:
        print(f"Lecture {feed}")
        all_jobs.extend(fetch_rss(feed))
    print(f"{len(all_jobs)} offres trouvees")
    inserted = insert_jobs(all_jobs)
    print(f"{inserted} offres traitees (nouvelles + doublons ignores)")
