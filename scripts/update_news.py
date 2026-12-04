import json
import re
import html
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone, timedelta
from email.utils import parsedate_to_datetime
from pathlib import Path

TZ_TW = timezone(timedelta(hours=8))
DAYS = 7
MAX_ITEMS = 100

BRANDS = [
    ("Tomica Limited Vintage", ["tomica limited vintage", "tlv"]),
    ("Tomica", ["tomica"]),
    ("Mini GT", ["mini gt", "minigt"]),
    ("Tarmac Works", ["tarmac works"]),
    ("INNO64", ["inno64", "inno 64"]),
    ("POP RACE", ["pop race", "poprace"]),
    ("Para64", ["para64", "para 64"]),
    ("Hobby Japan", ["hobby japan"]),
    ("Kyosho", ["kyosho"]),
    ("LCD Models", ["lcd models", "lcd model"]),
    ("AR Box", ["ar box", "arbox"]),
    ("Bburago", ["bburago"]),
]

# Search each brand with explicit scale/model-car context to reduce unrelated results.
FEEDS = [
    '"Tomica" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Tomica Limited Vintage" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Mini GT" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Tarmac Works" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"INNO64" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"POP RACE" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Para64" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Hobby Japan" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Kyosho" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"LCD Models" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"AR Box" ("1:64" OR "1/64" OR diecast OR "model car")',
    '"Bburago" ("1:64" OR "1/64" OR diecast OR "model car")',
]

SCALE_TERMS = ("1:64", "1/64", "diecast", "die-cast", "die cast", "model car", "scale model")
NOISE_TERMS = (
    "gift guide", "christmas gift", "buying guide", "unboxing", "versus",
    " vs ", "game guide", "video game", "remote control", "rc car", "for $", "deal of the day", "discount", "coupon", "price drop"
)

def clean_text(value):
    value = re.sub(r"<[^>]+>", " ", value or "")
    value = html.unescape(value)
    return re.sub(r"\s+", " ", value).strip()

def brand_for(title):
    lower = title.lower()
    for brand, terms in BRANDS:
        if any(re.search(r"(?<![a-z0-9])" + re.escape(term) + r"(?![a-z0-9])", lower) for term in terms):
            return brand
    return "其他品牌"

def is_relevant(title, summary):
    text = (title + " " + summary).lower()
    if any(term in text for term in NOISE_TERMS):
        return False
    return any(term in text for term in SCALE_TERMS)

def translate_zh(text):
    if not text:
        return ""
    params = urllib.parse.urlencode({"client":"gtx","sl":"auto","tl":"zh-TW","dt":"t","q":text[:4500]})
    url = "https://translate.googleapis.com/translate_a/single?" + params
    request = urllib.request.Request(url, headers={"User-Agent":"Mozilla/5.0"})
    try:
        with urllib.request.urlopen(request, timeout=15) as response:
            payload = json.loads(response.read().decode("utf-8"))
        translated = "".join(part[0] for part in payload[0] if part and part[0])
        return translated.strip() or text
    except Exception as exc:
        print(f"Translation unavailable; retaining source text: {exc}")
        return text

def classify(text):
    lower = text.lower()
    if any(word in lower for word in ["pre-order", "preorder", "on sale", "release date", "available now", "預購", "發售"]):
        return "預購／發售"
    if any(word in lower for word in ["taiwan", "台灣", "代理", "distributor"]):
        return "台灣代理情報"
    if any(word in lower for word in ["new", "announce", "新品", "launch", "revealed"]):
        return "新品情報"
    return "其他消息"

def main():
    items, seen_links, seen_titles = [], set(), set()
    cutoff = datetime.now(timezone.utc) - timedelta(days=DAYS)

    for query in FEEDS:
        url = "https://news.google.com/rss/search?" + urllib.parse.urlencode({
            "q": query + f" when:{DAYS}d",
            "hl": "zh-TW", "gl": "TW", "ceid": "TW:zh-Hant"
        })
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (compatible; DCG-NewsBot/1.1)"})
        try:
            with urllib.request.urlopen(request, timeout=25) as response:
                root = ET.fromstring(response.read())
        except Exception as exc:
            print(f"Feed failed ({query}): {exc}")
            continue

        for node in root.findall("./channel/item"):
            title = clean_text(node.findtext("title"))
            link = (node.findtext("link") or "").strip()
            description = clean_text(node.findtext("description"))
            source_node = node.find("source")
            source = clean_text(source_node.text if source_node is not None else "")
            if not title or not link or link in seen_links:
                continue

            pub = node.findtext("pubDate") or ""
            try:
                dt = parsedate_to_datetime(pub)
                if dt.tzinfo is None:
                    dt = dt.replace(tzinfo=timezone.utc)
                if dt < cutoff:
                    continue
                date = dt.astimezone(TZ_TW).strftime("%Y-%m-%d %H:%M")
            except Exception:
                continue

            if not is_relevant(title, description):
                continue

            normalized_title = re.sub(r"[^a-z0-9]+", "", title.lower())
            if normalized_title in seen_titles:
                continue

            seen_links.add(link)
            seen_titles.add(normalized_title)
            combined = title + " " + description
            items.append({
                "title": title,
                "title_zh": "",
                "link": link,
                "summary": description[:260],
                "summary_zh": "",
                "source": source or "Google News RSS",
                "date": date,
                "brand": brand_for(title),
                "type": classify(combined)
            })

    items.sort(key=lambda item: item["date"], reverse=True)
    for item in items[:MAX_ITEMS]:
        item["title_zh"] = translate_zh(item["title"])
        item["summary_zh"] = translate_zh(item["summary"]) if item["summary"] else ""
    output = {
        "updated": datetime.now(TZ_TW).strftime("%Y-%m-%d %H:%M（台灣時間）"),
        "items": items[:MAX_ITEMS]
    }
    target = Path("data/news.json")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(output, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Saved {len(output['items'])} relevant news items.")
    if not output["items"]:
        print("No items passed the strict 1:64/diecast relevance filter.")

if __name__ == "__main__":
    main()
