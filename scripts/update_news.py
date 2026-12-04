import json
import re
import html
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone, timedelta
from email.utils import parsedate_to_datetime
from pathlib import Path

FEEDS = [
    "Tomica 1:64 diecast",
    "Tomica Limited Vintage TLV new release",
    "Mini GT 1:64 new release",
    "Tarmac Works 1:64 diecast",
    "INNO64 1:64 model car",
    "POP RACE 1:64 diecast",
    "Para64 1:64 model car",
    "Hobby Japan 1:64 diecast",
    "Kyosho 1:64 model car",
    "LCD Models 1:64 diecast",
    "AR Box 1:64 model car",
    "Bburago 1:64 diecast",
]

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

def clean_text(value):
    value = re.sub(r"<[^>]+>", " ", value or "")
    value = html.unescape(value)
    return re.sub(r"\\s+", " ", value).strip()

def brand_for(text):
    lower = text.lower()
    for brand, terms in BRANDS:
        if any(term in lower for term in terms):
            return brand
    return "其他品牌"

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
    items, seen = [], set()
    for query in FEEDS:
        url = "https://news.google.com/rss/search?" + urllib.parse.urlencode({
            "q": query + " when:7d",
            "hl": "en-US", "gl": "US", "ceid": "US:en"
        })
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 DCG-NewsBot/1.0"})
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
            if not title or not link or link in seen:
                continue
            seen.add(link)
            combined = title + " " + description
            pub = node.findtext("pubDate") or ""
            try:
                dt = parsedate_to_datetime(pub)
                date = dt.astimezone(timezone(timedelta(hours=8))).strftime("%Y-%m-%d %H:%M")
            except Exception:
                date = ""
            items.append({
                "title": title,
                "link": link,
                "summary": description[:260],
                "source": source or "Google News RSS",
                "date": date,
                "brand": brand_for(combined),
                "type": classify(combined)
            })

    items.sort(key=lambda item: item["date"], reverse=True)
    output = {
        "updated": datetime.now(timezone(timedelta(hours=8))).strftime("%Y-%m-%d %H:%M（台灣時間）"),
        "items": items[:100]
    }
    target = Path("data/news.json")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(output, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Saved {len(output['items'])} news items.")

if __name__ == "__main__":
    main()
