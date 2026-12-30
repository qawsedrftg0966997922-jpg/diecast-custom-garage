import json
import re
import html
import urllib.parse
import urllib.request
import time
from concurrent.futures import ThreadPoolExecutor
import xml.etree.ElementTree as ET
from datetime import datetime, timezone, timedelta
from email.utils import parsedate_to_datetime
from pathlib import Path

TW = timezone(timedelta(hours=8))
DAYS = 7
MAX_ITEMS = 120
MAX_TRANSLATIONS_PER_RUN = 16
RECENT_KEEP_DAYS = 5
_translation_count = 0
_translation_disabled = False
QUERIES = [
    '"new car" OR "all-new car" OR "new model" launch reveal 2026',
    '"2027 model" car unveiled OR announced OR launched',
    'automaker official newsroom new vehicle launch 2026',
    'Mercedes-Benz OR Mercedes-AMG OR Maybach new model 2026',
    'BMW OR Rolls-Royce new model 2026 reveal',
    'Audi OR Porsche OR Bentley new model 2026',
    'Toyota OR Lexus OR Honda OR Nissan new model 2026',
    'Ferrari OR Lamborghini OR Bugatti OR McLaren new car 2026',
    'China car launch BYD Yangwang Zeekr Nio Li Auto Aito 2026',
    'electric vehicle new model launch 2026 SUV sedan MPV',
    'Taiwan new car launch price 2026 automotive',
    'pickup truck van commercial vehicle new model 2026',
    'concept car prototype production announcement 2026',
    # CARNEWS / 一手車訊：獨立定向搜尋，補足台灣新車上市、試駕與品牌新聞
    'site:carnews.com/newcars/ 新車發表 OR 新車上市 OR 新車改款',
    'site:carnews.com/newcars/news/ 台灣新車 售價 規格 發表',
    'site:carnews.com/feature_story/newcar/ 新車試駕 OR 豪華車 OR 超跑',
    'site:carnews.com/feature_story/newcar/ 新世代 OR 小改款 OR 大改款',
    'site:carnews.com/ 一手車訊 汽車 試駕 新車',
    'site:carnews.com/ 車廠正式發表 汽車新車 台灣',
    # Taiwan-market launches and local distributor announcements, searched separately
    # so domestic pricing and availability are not drowned out by global reveal stories.
    'site:carnews.com 台灣上市 售價 新車 Luxgen OR CMC OR MG OR Skoda OR Ford',
    'site:carnews.com 台灣新車上市 Toyota OR Lexus OR Honda OR Nissan OR Mazda OR Subaru',
    'site:carnews.com 台灣新車上市 Hyundai OR Kia OR Volkswagen OR Mercedes-Benz OR BMW OR Audi',
    'site:carnews.com 台灣新車上市 Volvo OR Peugeot OR Citroen OR Opel OR Renault OR Suzuki',
    'site:carnews.com 台灣商用車 卡車 貨車 新車發表 OR 上市',
    'site:carnews.com 電動車 油電車 台灣上市 售價 新車',
    'site:carnews.com 豪華車 超跑 新車發表 台灣上市 售價',
    'site:carnews.com MPV 七人座 廂型車 新車上市 台灣',
    # Taiwan automotive desks: prioritize domestic launch, pricing and verified product news.
    'site:sicar.com.tw/news/domestic 新車上市 售價 發表 台灣',
    'site:cars.tvbs.com.tw/car-news/local-news 新車上市 售價 台灣',
    'site:news.u-car.com.tw 台灣新車上市 發表 售價 2026',
    'site:auto-online.com.tw/news 新車上市 台灣 售價 規格',
    'site:allmycar.com.tw/index.php/roll-out 新車上市 台灣',
    # Manufacturer newsroom signals: separate official announcements from media reporting.
    'site:media.mercedes-benz.com new model press release 2026',
    'site:press.bmwgroup.com new model launch 2026',
    'site:global.toyota/en/newsroom new model 2026',
    'site:global.honda/en/newsroom new model launch 2026',
    'site:media.stellantis.com new vehicle launch 2026',
]

def clean(value):
    value = re.sub(r"<[^>]+>", " ", value or "")
    return re.sub(r"\s+", " ", html.unescape(value)).strip()


def title_key(title, source=""):
    value = clean(title).lower()
    source_name = clean(source).lower()
    if source_name:
        value = re.sub(r"\s*[-–—|｜:]\s*" + re.escape(source_name) + r"\s*$", "", value, flags=re.I)
    return re.sub(r"[^a-z0-9\u3400-\u9fff]+", "", value)

def canonical_link_key(link):
    try:
        parsed = urllib.parse.urlsplit(link)
        host = (parsed.hostname or "").lower()
        path = parsed.path.rstrip("/")
        ignored = {"fbclid", "gclid", "ref", "source"}
        query = [(key, value) for key, value in urllib.parse.parse_qsl(parsed.query, keep_blank_values=True)
                 if not key.lower().startswith("utm_") and key.lower() not in ignored]
        return urllib.parse.urlunsplit(("https", host, path, urllib.parse.urlencode(sorted(query)), ""))
    except Exception:
        return (link or "").split("#", 1)[0].rstrip("/")


def translate_zh(text):
    global _translation_count, _translation_disabled
    if not text or re.search(r"[\u3400-\u9fff]", text):
        return text
    if _translation_disabled or _translation_count >= MAX_TRANSLATIONS_PER_RUN:
        return text
    params = urllib.parse.urlencode({"client":"gtx","sl":"auto","tl":"zh-TW","dt":"t","q":text[:3500]})
    request = urllib.request.Request(
        "https://translate.googleapis.com/translate_a/single?" + params,
        headers={"User-Agent":"Mozilla/5.0 (compatible; DCG-AutoNews/1.0)"}
    )
    try:
        if _translation_count:
            time.sleep(1.2)
        _translation_count += 1
        with urllib.request.urlopen(request, timeout=10) as response:
            payload = json.loads(response.read().decode("utf-8"))
        translated = "".join(part[0] for part in payload[0] if part and part[0]).strip()
        return translated or text
    except Exception as exc:
        if "429" in str(exc):
            _translation_disabled = True
            print("Translation rate-limited; retaining source-language headlines.")
        else:
            print(f"Translation unavailable; retaining source text: {exc}")
        return text

def category(text):
    t = text.lower()
    if any(x in t for x in ["concept", "prototype", "show car", "概念車", "原型車"]):
        return "概念車／原型車"
    if any(x in t for x in ["heavy truck", "commercial vehicle", "light truck", "pickup", "卡車", "貨車", "商用車", "皮卡"]):
        return "商用車／卡車"
    if any(x in t for x in ["mpv", "minivan", "people mover", "minibus", "廂型車", "多功能休旅", "七人座"]):
        return "MPV／廂型車"
    if any(x in t for x in ["plug-in hybrid", "phev", "hybrid", "e:hev", "油電", "插電式", "油電混合"]):
        return "油電／混合動力"
    if any(x in t for x in ["electric", " ev ", "battery", "電動", "純電"]):
        return "電動車"
    if any(x in t for x in ["facelift", "refresh", "改款", "小改款", "中期改款"]):
        return "改款／更新"
    if any(x in t for x in ["supercar", "hypercar", "amg", "m performance", "性能", "跑車"]):
        return "性能／跑車"
    if any(x in t for x in ["suv", "crossover", "休旅"]):
        return "SUV／跨界"
    if any(x in t for x in ["正式在台上市", "台灣上市", "臺灣上市", "國內上市", "正式登台", "台灣導入", "導入台灣"]):
        return "台灣上市／導入"
    if any(x in t for x in ["預售", "預購", "開放接單", "開放訂購", "啟動預售"]):
        return "預售／接單"
    if any(x in t for x in ["國內首演", "國內首度亮相", "台灣首演", "國內亮相"]):
        return "台灣首演／亮相"
    if any(x in t for x in ["新年式", "年式更新", "model year", "年式車型"]):
        return "新年式／年式更新"
    if any(x in t for x in ["price", "pricing", "on sale", "order", "上市", "售價", "預售"]):
        return "上市／價格"
    return "新車發表"

def event_type(text, link=""):
    t = (text or "").lower()
    if any(x in t for x in ["台灣上市", "臺灣上市", "正式在台上市", "在台上市", "國內上市", "台灣開賣", "台灣導入", "導入台灣", "國內導入"]):
        return "台灣上市／導入"
    if any(x in t for x in ["國內首演", "國內首度亮相", "台灣首演", "國內亮相"]):
        return "台灣首演／亮相"
    if any(x in t for x in ["預售", "預購", "開放接單", "開放訂購", "啟動預售"]):
        return "預售／接單"
    if any(x in t for x in ["新年式", "年式更新", "model year", "年式車型"]):
        return "新年式／年式更新"
    if any(x in t for x in ["world premiere", "global debut", "全球首發", "全球發表", "全球亮相"]):
        return "全球發表／首演"
    if any(x in t for x in ["price announced", "pricing announced", "售價公布", "正式售價", "售價出爐"]):
        return "售價公布"
    if any(x in t for x in ["recall", "召回", "召修"]):
        return "召回／安全公告"
    if is_taiwan_media(link) and any(x in t for x in ["國內", "台灣", "臺灣", "台灣市場", "台灣售價", "總代理"]):
        if any(x in t for x in ["首演", "首度亮相", "亮相", "發表時間公布"]):
            return "台灣首演／亮相"
        if any(x in t for x in ["上市", "開賣", "正式發表", "售價公布", "正式售價"]):
            return "台灣上市／導入"
    if is_taiwan_media(link) and "萬元" in t and any(x in t for x in ["上市", "開賣", "售價"]):
        return "台灣上市／導入"
    return "新車動態"


def brand(text):
    low = text.lower()
    if re.search(r"\bvw\b", low):
        return "Volkswagen"
    names = [
        "Mercedes-Maybach","Mercedes-Benz","Rolls-Royce","Aston Martin","Land Rover",
        "Volkswagen","Hyundai","Genesis","Lamborghini","Ferrari","McLaren","Porsche",
        "Bentley","Bugatti","Maserati","BMW","MINI","Audi","Toyota","Lexus","Honda",
        "Nissan","Mazda","Subaru","Suzuki","Mitsubishi","BYD","Yangwang","仰望",
        "Zeekr","Nio","蔚來","Li Auto","理想","Aito","問界","Xpeng","小鵬",
        "Geely","吉利","Chery","奇瑞","Ford","Chevrolet","Cadillac","Tesla",
        "Lucid","Rivian","Volvo","Polestar","Kia","Renault","Peugeot","Fiat",
        "Dodge","Jeep","Ram","GMC","Isuzu","Ford","Luxgen","納智捷","CMC","MG","Škoda","Skoda",
        "Citroën","Citroen","Opel","Peugeot","Renault","Dacia","SEAT","Cupra","Alfa Romeo",
        "Lancia","DS Automobiles","Genesis","Infiniti","Acura","Buick","Lincoln","Chrysler",
        "Hino","FUSO","Mitsubishi Fuso","UD Trucks","Scania","DAF","MAN","Iveco","KGM","SsangYong",
        "VinFast","Tata","Mahindra","Omoda","Jaecoo","Deepal","Avatr","Aion","GAC","Changan",
        "Leapmotor","XPeng","Xpeng","Ora","Wey","Tank","Hongqi","紅旗","小米汽車","Xiaomi",
        "Caterham","Lotus","Smart","Alpine","Morgan","Abarth","Voyah","IM Motors","Great Wall Motor"
    ]
    # Match longer marque names first (e.g. Mitsubishi Fuso before Mitsubishi)
    # and use word boundaries for Latin names to avoid accidental substrings.
    for name in sorted(names, key=len, reverse=True):
        if re.fullmatch(r"[A-Za-z0-9 .&'’/-]+", name):
            # Permit model digits immediately after a marque (Mazda3, BMW i3)
            # while still preventing matches inside unrelated words.
            pattern = r"(?<![a-z])" + re.escape(name.lower()) + r"(?![a-z])"
            if re.search(pattern, low):
                return name
        elif name.lower() in low:
            return name
    return "綜合／其他"

VEHICLE_TERMS = [
    "car", "vehicle", "automobile", "suv", "sedan", "coupe", "crossover",
    "pickup", "truck", "van", "sports car", "supercar", "hypercar",
    "motorcycle", "motorbike", "汽車", "新車", "車款", "車型", "車輛", "車系", "車廠",
    "休旅", "房車", "轎車", "跑車", "電動車", "概念車", "機車", "重機", "汽車品牌"
]
NEWS_TERMS = [
    "new ", "all-new", "unveil", "reveal", "launch", "announce", "debut",
    "facelift", "refresh", "redesign", "2027 model", "2028 model",
    "concept", "prototype", "preorder", "pre-order", "on sale",
    "start production", "production begins", "發表", "首發", "全球首發",
    "亮相", "揭曉", "新車", "改款", "小改款", "大改款", "上市",
    "預售", "預購", "量產", "發售", "新世代", "換代", "試駕", "導入", "預告"
]
NOISE_TERMS = [
    "earnings call", "reliability ranking", "most reliable", "comparison results",
    "travel bag", "luggage collection", "fashion collection", "collaboration bag",
    "聯名包", "包款", "旅行包", "可靠汽車品牌", "車款比較結果",
    "市場盤點", "銷量盤點", "市場分析", "投票拿", "金car獎"
]

def is_relevant(title, summary):
    t = (title or "").lower()
    if any(term in t for term in NOISE_TERMS):
        return False
    combined = t + " " + (summary or "").lower()
    has_vehicle = any(term in combined for term in VEHICLE_TERMS)
    has_news = any(term in combined for term in NEWS_TERMS)
    return has_vehicle and has_news

TAIWAN_MEDIA_DOMAINS = (
    "carnews.com", "news.u-car.com.tw", "sicar.com.tw",
    "cars.tvbs.com.tw", "auto-online.com.tw", "allmycar.com.tw",
)

def is_taiwan_media(link):
    host = (urllib.parse.urlparse(link or "").hostname or "").lower()
    return any(host == domain or host.endswith("." + domain)
               for domain in TAIWAN_MEDIA_DOMAINS)


def market_region(text, link=""):
    combined = (text or "").lower()
    host = (urllib.parse.urlparse(link).hostname or "").lower()
    taiwan_markers = [
        "台灣上市", "臺灣上市", "國內上市", "正式在台上市", "在台上市",
        "台灣市場", "台灣售價", "台灣總代理", "台灣導入", "導入台灣",
        "國內發表", "台灣發表", "台灣開賣", "台灣販售", "台灣接單",
        "台灣引進", "台灣預售", "台灣上市時間", "國內導入",
    ]
    if any(marker in combined for marker in taiwan_markers):
        return "台灣市場"
    overseas_markers = [
        "日本市場", "美國市場", "歐洲市場", "中國市場", "韓國市場",
        "海外上市", "日本亮相", "日本發表", "美國上市", "歐洲上市",
    ]
    if any(marker in combined for marker in overseas_markers):
        return "海外市場"
    local_event = any(marker in combined for marker in [
        "國內", "台灣", "臺灣", "總代理", "國產", "正式上市", "震撼上市",
    ])
    local_price_launch = "萬元" in combined and any(
        marker in combined for marker in ["上市", "開賣", "售價", "發表"]
    )
    if is_taiwan_media(link) and (local_event or local_price_launch):
        return "台灣市場"
    if any(marker in combined for marker in ["日本", "美國", "歐洲", "中國", "韓國"]):
        return "海外市場" if host.endswith("carnews.com") else "全球／市場未明"
    return "全球／市場未明"


OFFICIAL_SOURCE_DOMAINS = (
    "media.mercedes-benz.com", "group-media.mercedes-benz.com",
    "press.bmwgroup.com", "bmwgroup.com", "global.toyota",
    "global.honda", "hondanews.com", "media.stellantis.com",
    "media.ford.com", "media.volvocars.com", "media.audi.com",
    "newsroom.porsche.com", "press.bentleymotors.com",
    "media.lamborghini.com", "newsroom.mazda.com",
    "hyundai.com", "kia.com",
)

OFFICIAL_SOURCE_NAMES = (
    "mercedes-benz media", "bmw group press", "bmw pressclub",
    "toyota newsroom", "toyota global newsroom", "honda newsroom",
    "hyundai motor group", "hyundai newsroom", "ford media center",
    "volkswagen newsroom", "stellantis media", "porsche newsroom",
    "audi media", "mazda newsroom", "kia global media",
)

def is_official_source(source, link):
    source_text = (source or "").lower()
    host = (urllib.parse.urlparse(link or "").hostname or "").lower()
    if any(name in source_text for name in OFFICIAL_SOURCE_NAMES):
        return True
    return any(host == domain or host.endswith("." + domain)
               for domain in OFFICIAL_SOURCE_DOMAINS)


def valid_image_url(candidate):
    candidate = html.unescape((candidate or "").strip())
    parsed = urllib.parse.urlparse(candidate)
    host = (parsed.hostname or "").lower()
    if parsed.scheme != "https" or not host:
        return False
    # Google News may expose generic thumbnails; publisher assets that are
    # clearly logos, avatars, icons or tracking pixels are not useful article photos.
    if host.endswith("googleusercontent.com") or host.endswith("gstatic.com"):
        return False
    path = parsed.path.lower()
    if any(token in path for token in (
        "logo", "favicon", "avatar", "icon", "placeholder", "default-image",
        "default_thumb", "sprite", "tracking", "pixel", "spacer", "blank"
    )):
        return False
    if any(token in candidate.lower() for token in ("1x1.gif", "pixel.gif", "blank.gif")):
        return False
    return True

def extract_image(node):
    # Prefer image URLs explicitly supplied by the publisher's RSS feed.
    candidates = []
    for child in list(node):
        tag = child.tag.lower()
        if tag.endswith("}content") or tag.endswith("}thumbnail") or tag.endswith("}image") or tag == "enclosure":
            url = child.attrib.get("url") or child.attrib.get("href")
            if url:
                candidates.append(url.strip())
    description = node.findtext("description") or ""
    candidates.extend(re.findall(r"<img[^>]+src=['\"]([^'\"]+)['\"]", description, flags=re.I))
    for candidate in candidates:
        candidate = html.unescape(candidate)
        if valid_image_url(candidate):
            return candidate
    return ""

def resolve_google_news_url(link):
    # Google News RSS links are opaque redirects. Resolve them through the
    # same batchexecute endpoint used by Google News, then fetch the publisher.
    parsed = urllib.parse.urlparse(link)
    if parsed.hostname not in ("news.google.com", "www.news.google.com"):
        return link
    try:
        article_id = parsed.path.rstrip("/").split("/")[-1]
        if not article_id:
            return ""
        headers = {
            "User-Agent": "Mozilla/5.0 (compatible; DCG-AutoNews/1.0)",
            "Cookie": "CONSENT=YES+cb; SOCS=CAI",
        }
        page_req = urllib.request.Request(
            f"https://news.google.com/rss/articles/{article_id}",
            headers=headers,
        )
        with urllib.request.urlopen(page_req, timeout=20) as response:
            page = response.read().decode("utf-8", errors="ignore")
        sg = re.search(r'data-n-a-sg="([^"]+)"', page)
        ts = re.search(r'data-n-a-ts="([^"]+)"', page)
        if not sg or not ts:
            return ""
        inner = (
            '["garturlreq",[["X","X",["X","X"],null,null,1,1,"US:en",null,1,'
            'null,null,null,null,null,0,1],"X","X",1,[1,1,1],1,1,null,0,0,null,0],'
            f'"{article_id}",{ts.group(1)},"{sg.group(1)}"]'
        )
        body = urllib.parse.urlencode({
            "f.req": json.dumps([[["Fbv4je", inner, None, "generic"]]])
        }).encode()
        post_headers = dict(headers)
        post_headers["Content-Type"] = "application/x-www-form-urlencoded;charset=UTF-8"
        post_req = urllib.request.Request(
            "https://news.google.com/_/DotsSplashUi/data/batchexecute?rpcids=Fbv4je",
            data=body,
            headers=post_headers,
        )
        with urllib.request.urlopen(post_req, timeout=20) as response:
            raw = response.read().decode("utf-8", errors="ignore")
        payload = raw.split("\n\n", 1)[-1]
        rows = json.loads(payload)
        for row in rows:
            if isinstance(row, list) and len(row) > 2 and row[2]:
                result = json.loads(row[2])
                if isinstance(result, list) and len(result) > 1:
                    target = result[1]
                    target_parsed = urllib.parse.urlparse(target)
                    if target_parsed.scheme == "https" and target_parsed.netloc:
                        return target
    except Exception as exc:
        print(f"Google News URL resolve failed: {exc}")
    return ""

def page_image(link):
    # If RSS has no image, try the publisher article's Open Graph / Twitter image.
    try:
        req = urllib.request.Request(link, headers={"User-Agent":"Mozilla/5.0 (compatible; DCG-AutoNews/1.0)"})
        with urllib.request.urlopen(req, timeout=8) as response:
            final_url = response.geturl()
            final_host = (urllib.parse.urlparse(final_url).hostname or "").lower()
            # Google News' generic preview image is not a publisher vehicle photo.
            if "news.google." in final_host or final_host.endswith("google.com"):
                return ""
            page = response.read(900_000).decode("utf-8", errors="ignore")
        patterns = [
            r"<meta[^>]+property=['\"]og:image(?::secure_url)?['\"][^>]+content=['\"]([^'\"]+)['\"]",
            r"<meta[^>]+content=['\"]([^'\"]+)['\"][^>]+property=['\"]og:image(?::secure_url)?['\"]",
            r"<meta[^>]+name=['\"]twitter:image(?::src)?['\"][^>]+content=['\"]([^'\"]+)['\"]",
            r"<meta[^>]+content=['\"]([^'\"]+)['\"][^>]+name=['\"]twitter:image(?::src)?['\"]"
        ]
        for pattern in patterns:
            match = re.search(pattern, page, flags=re.I)
            if match:
                candidate = html.unescape(match.group(1)).strip()
                if valid_image_url(candidate):
                    return candidate
    except Exception:
        pass
    return ""

def main():
    items, links, titles = [], set(), set()
    cutoff = datetime.now(timezone.utc) - timedelta(days=DAYS)
    for query in QUERIES:
        params = urllib.parse.urlencode({
            "q": query + f" when:{DAYS}d",
            "hl": "zh-TW", "gl": "TW", "ceid": "TW:zh-Hant"
        })
        url = "https://news.google.com/rss/search?" + params
        req = urllib.request.Request(url, headers={"User-Agent":"Mozilla/5.0 (compatible; DCG-AutoNews/1.0)"})
        try:
            with urllib.request.urlopen(req, timeout=20) as response:
                root = ET.fromstring(response.read())
        except Exception as exc:
            print(f"RSS query failed: {query}: {exc}")
            continue
        for node in root.findall("./channel/item"):
            title = clean(node.findtext("title"))
            link = (node.findtext("link") or "").strip()
            summary = clean(node.findtext("description"))
            source_node = node.find("source")
            source = clean(source_node.text if source_node is not None else "")
            if not title or not link or link in links or not is_relevant(title, summary):
                continue
            try:
                dt = parsedate_to_datetime(node.findtext("pubDate") or "")
                if dt.tzinfo is None:
                    dt = dt.replace(tzinfo=timezone.utc)
                if dt < cutoff:
                    continue
                date = dt.astimezone(TW).strftime("%Y-%m-%d %H:%M")
            except Exception:
                continue
            key = re.sub(r"[^a-z0-9\u4e00-\u9fff]+", "", title.lower())
            if key in titles:
                continue
            links.add(link); titles.add(key)
            full = title + " " + summary
            status = "車廠官方來源" if is_official_source(source, link) else "媒體報導／待官方核實"
            image_url = extract_image(node)
            items.append({
                "title": title,
                "title_zh": "",
                "summary": summary[:420],
                "summary_zh": "",
                "link": link,
                "source": source or "Google News RSS",
                "date": date,
                # Headline-only attribution avoids confusing engine suppliers with the marque.
                "brand": brand(title),
                "type": category(full),
                "event_type": event_type(full, link),
                "status": status,
                "image": image_url,
                "image_source": "新聞來源 RSS" if image_url else ""
            })

    # Keep up to two recent unique previous headlines when a poll returns few
    # new stories, so the news page remains useful on quiet news days.
    target = Path("data/car-news.json")
    try:
        previous = json.loads(target.read_text(encoding="utf-8"))
        previous_items = previous.get("items", [])
    except (OSError, json.JSONDecodeError):
        previous_items = []
    recent_cutoff = datetime.now(TW) - timedelta(days=RECENT_KEEP_DAYS)
    known = {title_key(x.get("title", ""), x.get("source", "")) for x in items}
    carried = 0
    for old in previous_items:
        if len(items) >= 3 or carried >= 2:
            break
        try:
            old_date = datetime.strptime(old.get("date", "")[:16], "%Y-%m-%d %H:%M").replace(tzinfo=TW)
        except (TypeError, ValueError):
            continue
        key = title_key(old.get("title", ""), old.get("source", ""))
        if old_date < recent_cutoff or not key or key in known:
            continue
        saved = dict(old)
        saved["carryover"] = True
        items.append(saved)
        known.add(key)
        carried += 1

    items.sort(key=lambda x: x["date"], reverse=True)
    # Resolve every Google News redirect, not only image-less stories:
    # the article card must open the original publisher page rather than Google News.
    google_items = [item for item in items if (urllib.parse.urlparse(item["link"]).hostname or "").lower() in ("news.google.com", "www.news.google.com")]
    with ThreadPoolExecutor(max_workers=3) as pool:
        resolved = list(pool.map(lambda row: resolve_google_news_url(row["link"]), google_items))
    for item, publisher_url in zip(google_items, resolved):
        if publisher_url:
            item["link"] = publisher_url
            host = (urllib.parse.urlparse(publisher_url).hostname or "").lower()
            item["source"] = "車訊網 CARNEWS" if host.endswith("carnews.com") else host
            if host.endswith("carnews.com"):
                item["source_type"] = "台灣汽車媒體／一手車訊"

    # Never publish an unresolved Google News wrapper as if it were a publisher article.
    # These opaque URLs can hide evergreen spec hubs or unrelated landing pages.
    unresolved_google = [
        item for item in items
        if (urllib.parse.urlparse(item.get("link", "")).hostname or "").lower()
        in ("news.google.com", "www.news.google.com")
    ]
    if unresolved_google:
        print(f"Removed {len(unresolved_google)} unresolved Google News redirects.")
    items = [item for item in items if item not in unresolved_google]

    # Re-evaluate source provenance after redirect resolution, then label every
    # story's market instead of leaving non-CARNEWS items unclassified.
    for item in items:
        host = (urllib.parse.urlparse(item.get("link", "")).hostname or "").lower()
        if host.endswith("carnews.com"):
            item["source"] = "車訊網 CARNEWS"
            item["source_type"] = "台灣汽車媒體／一手車訊"
            item["status"] = "媒體報導／待官方核實"
        elif is_official_source(item.get("source", ""), item.get("link", "")):
            item["status"] = "車廠官方來源"
            item["source_type"] = "車廠官方新聞室"
        else:
            item["source_type"] = item.get("source_type") or "汽車媒體／新聞來源"
        item["market"] = market_region(
            item.get("title", "") + " " + item.get("summary", ""),
            item.get("link", "")
        )
        # Reclassify retained records too, so older headlines inherit the same rules.
        item["brand"] = brand(item.get("title", ""))
        item["event_type"] = event_type(
            item.get("title", "") + " " + item.get("summary", ""),
            item.get("link", "")
        )

    # Normalize CARNEWS attribution for both direct RSS links and resolved redirects.
    for item in items:
        host = (urllib.parse.urlparse(item.get("link", "")).hostname or "").lower()
        if host.endswith("carnews.com"):
            item["source"] = "車訊網 CARNEWS"
            item["source_type"] = "台灣汽車媒體／一手車訊"
            item["market"] = market_region(item.get("title","")+" "+item.get("summary",""), item.get("link",""))
            item["status"] = "媒體報導／待官方核實"

    # CARNEWS cleanup: keep actual automotive news/test-drive articles.
    # Evergreen model hubs and motorcycle-only stories are not new-car news.
    def keep_carnews_article(item):
        parsed = urllib.parse.urlparse(item.get("link", ""))
        host = (parsed.hostname or "").lower()
        if not host.endswith("carnews.com"):
            return True
        path = parsed.path.lower()
        blocked = ("/hub/", "/motorcycle/", "/usedcar/", "/used-car/",
                   "/motorcycle-news/", "/scooter/")
        if any(part in path for part in blocked):
            return False
        allowed = (path.startswith("/newcars/") or
                   path.startswith("/feature_story/newcar/") or
                   path.startswith("/news/"))
        return allowed

    before_carnews_filter = len(items)
    items = [item for item in items if keep_carnews_article(item)]
    print(f"CARNEWS article filter: {before_carnews_filter - len(items)} non-news/hub items removed.")
    # Deduplicate again by the resolved publisher URL and normalized headline.
    deduped, seen_urls, seen_titles = [], set(), set()
    for item in items:
        url_key = canonical_link_key(item.get("link", ""))
        headline_key = title_key(item.get("title_zh") or item.get("title", ""), item.get("source", ""))
        if (url_key and url_key in seen_urls) or (headline_key and headline_key in seen_titles):
            continue
        if url_key: seen_urls.add(url_key)
        if headline_key: seen_titles.add(headline_key)
        deduped.append(item)
    items = deduped
    # Fetch Open Graph / Twitter images from the actual publisher pages when RSS has no image.
    missing = [item for item in items if not item.get("image")]
    with ThreadPoolExecutor(max_workers=5) as pool:
        for item, image_url in zip(missing, pool.map(lambda row: page_image(row["link"]) if not row["link"].startswith("https://news.google.") else "", missing)):
            if image_url:
                item["image"] = image_url
                item["image_source"] = "新聞原文頁面圖片"
    # Never reuse one thumbnail for multiple unrelated articles.
    image_counts = {}
    for item in items:
        url = item.get("image", "")
        if url:
            image_counts[url] = image_counts.get(url, 0) + 1
    for item in items:
        if item.get("image") and image_counts.get(item["image"], 0) > 1:
            item["image"] = ""
            item["image_source"] = ""
    # Translate a bounded number of headlines and summaries per run. Chinese
    # originals remain unchanged; translation rate limits never fail collection.
    for item in items[:MAX_ITEMS]:
        item["title_zh"] = item.get("title_zh") or translate_zh(item.get("title", ""))
        item["summary_zh"] = item.get("summary_zh") or translate_zh(item.get("summary", "")[:160])

    output = {
        "updated": datetime.now(TW).strftime("%Y-%m-%d %H:%M（台灣時間）"),
        "coverage_days": DAYS,
        "items": items[:MAX_ITEMS]
    }
    target = Path("data/car-news.json")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(output, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Saved {len(output['items'])} car news items from {len(QUERIES)} RSS searches.")

if __name__ == "__main__":
    main()
