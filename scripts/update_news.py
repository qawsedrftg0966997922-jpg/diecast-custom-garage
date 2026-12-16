import json
import re
import html
import time
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone, timedelta
from email.utils import parsedate_to_datetime
from pathlib import Path

TZ_TW = timezone(timedelta(hours=8))
NEWS_DAY_START_HOUR = 6  # Taiwan time: hold 00:00–05:59 articles until 06:00
DAYS = 14
MAX_ITEMS = 100
RECENT_KEEP_DAYS = 7
MAX_TRANSLATIONS_PER_RUN = 12
_translation_count = 0
_translation_disabled = False

BRANDS = [
    ("Tomica Limited Vintage", ["tomica limited vintage", "tomica limited vintage neo", "tlv"]),
    ("Tomica", ["tomica", "トミカ", "多美卡"]),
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
    ("Era Car", ["era car", "eracar"]),
    ("Time Micro", ["time micro", "timemicro"]),
    ("GCD", ["gcd", "global64"]),
    ("Street Weapon", ["street weapon"]),
    ("M2 Machines", ["m2 machines", "m2 diecast"]),
]

FEEDS = []
for brand, terms in BRANDS:
    search_name = '"' + brand + '"'
    FEEDS.append(search_name + ' (diecast OR "model car" OR miniature OR "1:64" OR "1/64" OR preorder OR "new release" OR 新品 OR 新製品 OR 予約 OR 発売)')
FEEDS.extend([
    '"Tomica Limited Vintage" (new OR release OR preorder OR 新製品 OR 予約)',
    'site:takaratomy.co.jp/products/tomica (新製品 OR 発売 OR トミカ)',
    'site:tomytec.co.jp (トミカリミテッドヴィンテージ OR 新製品 OR 発売)',
    '"1:64 diecast" (new release OR preorder OR 2026 OR 2027)',
    '"1/64 scale model car" (new release OR preorder OR 2026 OR 2027)',
    '"Taiwan" ("1:64" OR diecast) (Tomica OR Mini GT OR Tarmac Works OR INNO64)',
])

SCALE_TERMS = ("1:64", "1/64", "diecast", "die-cast", "die cast", "model car", "scale model", "miniature", "ミニカー", "トミカ")
ACTION_TERMS = (
    "new", "release", "preorder", "pre-order", "pre order", "launch", "announce",
    "announced", "announcement", "revealed", "coming soon", "available", "2026",
    "2027", "新品", "新製品", "予約", "発売", "預購", "發售", "上市", "代理",
    "展會", "展覽", "expo", "show", "series", "model", "diecast", "ミニカー"
)
NOISE_TERMS = (
    "gift guide", "christmas gift", "buying guide", "game guide", "video game",
    "remote control", "rc car", "coupon", "discount code", "promo code",
    "clearance sale", "deal of the day", "price drop"
)

def clean_text(value):
    value = re.sub(r"<[^>]+>", " ", value or "")
    value = html.unescape(value)
    return re.sub(r"\s+", " ", value).strip()

def brand_for(title, summary=""):
    title_lower = title.lower()
    all_lower = (title + " " + summary).lower()
    for brand, terms in BRANDS:
        if any(re.search(r"(?<![a-z0-9])" + re.escape(term) + r"(?![a-z0-9])", title_lower) for term in terms):
            return brand
    for brand, terms in BRANDS:
        if any(term in all_lower for term in terms):
            return brand
    return "其他品牌"

def is_relevant(title, summary):
    text = (title + " " + summary).lower()
    if any(term in text for term in NOISE_TERMS):
        return False
    brand = brand_for(title, summary)
    has_scale_context = any(term in text for term in SCALE_TERMS)
    has_news_context = any(term in text for term in ACTION_TERMS)
    if brand != "其他品牌" and (has_scale_context or has_news_context):
        return True
    return has_scale_context and has_news_context

def title_key(title, source=""):
    """Normalize syndicated headlines so the same story is not shown twice."""
    value = clean_text(title).lower()
    source_name = clean_text(source).lower()
    if source_name:
        value = re.sub(r"\\s*[-–—|｜:]\\s*" + re.escape(source_name) + r"\\s*$", "", value, flags=re.I)
    # Google News appends the publisher name to many RSS headlines.
    value = re.sub(
        r"\\s*[-–—|｜:]\\s*(businessfocus|經濟日報|聯合新聞網|udn|yahoo(?:新聞|汽車)?|"
        r"車訊網|u-car新聞|自由時報|蘋果新聞網|汽車之家|新浪汽車|網易汽車|"
        r"carnews|motor1|carscoops|autocar|motortrend|car and driver)\\s*$",
        "",
        value,
        flags=re.I,
    )
    return re.sub(r"[^a-z0-9\\u3400-\\u9fff]+", "", value)

def translate_zh(text):
    global _translation_count, _translation_disabled
    if not text:
        return ""
    # Chinese source text is already readable; do not send it to Google Translate.
    if re.search(r"[\u3400-\u9fff]", text):
        return text
    if _translation_disabled or _translation_count >= MAX_TRANSLATIONS_PER_RUN:
        return text
    params = urllib.parse.urlencode({"client":"gtx","sl":"auto","tl":"zh-TW","dt":"t","q":text[:4500]})
    url = "https://translate.googleapis.com/translate_a/single?" + params
    request = urllib.request.Request(url, headers={"User-Agent":"Mozilla/5.0"})
    try:
        # Space requests out to reduce rate limiting.
        if _translation_count:
            time.sleep(1.2)
        _translation_count += 1
        with urllib.request.urlopen(request, timeout=12) as response:
            payload = json.loads(response.read().decode("utf-8"))
        translated = "".join(part[0] for part in payload[0] if part and part[0])
        return translated.strip() or text
    except Exception as exc:
        if "429" in str(exc):
            _translation_disabled = True
            print("Translation rate-limited (HTTP 429); skipping remaining translations this run.")
        else:
            print(f"Translation unavailable; retaining source text: {exc}")
        return text

def classify(text):
    lower = text.lower()
    if any(word in lower for word in ["taiwan", "台灣", "代理", "distributor", "總代理"]):
        return "台灣代理情報"
    if any(word in lower for word in ["pre-order", "preorder", "pre order", "on sale", "release date", "available now", "預購", "發售", "予約", "発売"]):
        return "預購／發售"
    if any(word in lower for word in ["expo", "show", "展會", "展覽", "イベント"]):
        return "展會／活動"
    if any(word in lower for word in ["new", "announce", "新品", "新製品", "launch", "revealed"]):
        return "新品情報"
    return "品牌消息"

def main():
    items, seen_links, seen_titles = [], set(), set()
    cutoff = datetime.now(timezone.utc) - timedelta(days=DAYS)

    for query in FEEDS:
        url = "https://news.google.com/rss/search?" + urllib.parse.urlencode({
            "q": query + f" when:{DAYS}d",
            "hl": "zh-TW", "gl": "TW", "ceid": "TW:zh-Hant"
        })
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (compatible; DCG-NewsBot/2.0)"})
        try:
            with urllib.request.urlopen(request, timeout=20) as response:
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
                published_tw = dt.astimezone(TZ_TW)
                now_tw = datetime.now(TZ_TW)
                # During the Taiwan 00:00–05:59 buffer, do not publish overnight
                # international news yet. It becomes eligible from 06:00 onward.
                if now_tw.hour < NEWS_DAY_START_HOUR and published_tw.date() == now_tw.date():
                    continue
                date = published_tw.strftime("%Y-%m-%d %H:%M")
            except Exception:
                continue

            if not is_relevant(title, description):
                continue

            normalized_title = re.sub(r"[^a-z0-9\u4e00-\u9fff]+", "", title.lower())
            if normalized_title in seen_titles:
                continue

            seen_links.add(link)
            seen_titles.add(normalized_title)
            combined = title + " " + description
            items.append({
                "title": title,
                "title_zh": "",
                "link": link,
                "summary": description[:320],
                "summary_zh": "",
                "source": source or "Google News RSS",
                "date": date,
                "brand": brand_for(title, description),
                "type": classify(combined)
            })

    # Keep a short rolling window from the previous successful run. This avoids
    # dropping still-relevant releases just because one RSS poll has no new items.
    today = datetime.now(TZ_TW).strftime("%Y-%m-%d")
    today_count = sum(1 for item in items if item.get("date", "").startswith(today))
    target = Path("data/news.json")
    try:
        previous_output = json.loads(target.read_text(encoding="utf-8"))
        previous_items = previous_output.get("items", [])
    except (OSError, json.JSONDecodeError):
        previous_items = []

    recent_cutoff = datetime.now(TZ_TW) - timedelta(days=RECENT_KEEP_DAYS)
    retained = 0
    # Keep at most two recent carryovers, and compare normalized headlines
    # rather than RSS URLs so syndicated copies of one story collapse to one item.
    existing_keys = {title_key(item.get("title_zh") or item.get("title", ""), item.get("source", "")) for item in items}
    for old_item in previous_items:
        if retained >= 2:
            break
        try:
            old_date = datetime.strptime(old_item.get("date", "")[:16], "%Y-%m-%d %H:%M").replace(tzinfo=TZ_TW)
        except (TypeError, ValueError):
            continue
        if old_date < recent_cutoff:
            continue
        old_key = title_key(old_item.get("title_zh") or old_item.get("title", ""), old_item.get("source", ""))
        if not old_key or old_key in existing_keys:
            continue
        carried = dict(old_item)
        carried["carryover"] = True
        items.append(carried)
        existing_keys.add(old_key)
        retained += 1

    if today_count == 0:
        print(f"No fresh news dated today; retained {retained} unique recent item(s) from the previous run.")

    items.sort(key=lambda item: item["date"], reverse=True)
    for item in items[:MAX_ITEMS]:
        if not item.get("title_zh"):
            item["title_zh"] = translate_zh(item["title"])
        if not item.get("summary_zh") and item.get("summary"):
            item["summary_zh"] = translate_zh(item["summary"])
    output = {
        "updated": datetime.now(TZ_TW).strftime("%Y-%m-%d %H:%M（台灣時間）"),
        "items": items[:MAX_ITEMS]
    }
    target = Path("data/news.json")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(output, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Saved {len(output['items'])} relevant news items from {len(FEEDS)} search feeds.")
    if not output["items"]:
        print("No relevant items found in the 30-day search window.")

if __name__ == "__main__":
    main()
