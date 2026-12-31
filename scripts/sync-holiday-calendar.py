#!/usr/bin/env python3
"""Refresh Taiwan public-holiday dates from the government open-data calendar."""
import json
import re
import urllib.parse
import urllib.request
from datetime import date, timedelta
from pathlib import Path

DATASET = "https://data.ntpc.gov.tw/api/datasets/308dcd75-6434-45bc-a95f-584da4fed251/json"
OUT = Path("data/holiday-calendar.json")
SOURCE = "https://www.dgpa.gov.tw/information?pid=12983&uid=2"

def fetch_year(year: int):
    query = urllib.parse.urlencode({"$filter": f"year eq {year}", "size": "1000"})
    url = f"{DATASET}?{query}"
    req = urllib.request.Request(url, headers={"User-Agent": "DCG-HolidayCalendar/1.0"})
    with urllib.request.urlopen(req, timeout=25) as response:
        rows = json.loads(response.read().decode("utf-8-sig"))
    if not isinstance(rows, list):
        raise ValueError(f"{year} calendar response is not a list")
    return rows

def theme_for(name: str) -> str:
    if "春節" in name or "除夕" in name: return "lunar-new-year"
    if "國慶" in name: return "national"
    if "和平" in name: return "peace"
    if "兒童" in name or "清明" in name: return "spring"
    if "端午" in name: return "dragon-boat"
    if "中秋" in name: return "mid-autumn"
    if "勞動" in name: return "labor"
    if "行憲" in name: return "winter"
    return "festival"

def slug(name: str) -> str:
    return re.sub(r"[^a-zA-Z0-9一-鿿]+", "-", name).strip("-")[:42] or "holiday"

def build(rows, year):
    holidays = []
    for row in rows:
        if str(row.get("isholiday", "")) != "2":
            continue
        name = str(row.get("name") or "").strip()
        raw_date = str(row.get("date") or "")[:10]
        if not name or not raw_date:
            continue
        try:
            date.fromisoformat(raw_date)
        except ValueError:
            continue
        holidays.append((raw_date, name))
    holidays.sort()
    groups = []
    for day, name in holidays:
        if groups and groups[-1]["title"] == name and date.fromisoformat(day) - date.fromisoformat(groups[-1]["end_date"]) == timedelta(days=1):
            groups[-1]["end_date"] = day
        else:
            groups.append({
                "holiday_key": f"gov-{year}-{slug(name)}",
                "year": year,
                "title": name,
                "start_date": day,
                "end_date": day,
                "theme_key": theme_for(name),
                "subtitle": f"{name}限定活動",
                "source_url": SOURCE,
                "priority": 50,
                "is_published": True
            })
    return groups

def main():
    current = date.today().year
    existing = {"updated_at": None, "source": SOURCE, "events": []}
    if OUT.exists():
        try:
            existing = json.loads(OUT.read_text(encoding="utf-8"))
        except Exception:
            pass
    by_key = {e.get("holiday_key"): e for e in existing.get("events", []) if e.get("holiday_key")}
    fetched_any = False
    for year in (current, current + 1):
        try:
            rows = fetch_year(year)
            events = build(rows, year)
            if events:
                fetched_any = True
                by_key = {key: value for key, value in by_key.items() if int(value.get("year", 0)) != year}
                for event in events:
                    by_key[event["holiday_key"]] = event
        except Exception as exc:
            print(f"Calendar fetch {year} skipped: {exc}")
    if not fetched_any and not by_key:
        raise RuntimeError("No calendar data available; refusing to write an empty calendar")
    new_events = sorted(by_key.values(), key=lambda e: (e["start_date"], -e.get("priority", 0)))
    old_events = sorted(existing.get("events", []), key=lambda e: (e.get("start_date", ""), -e.get("priority", 0)))
    changed = new_events != old_events
    result = {
        "updated_at": date.today().isoformat() if changed else existing.get("updated_at"),
        "source": SOURCE,
        "events": new_events
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {len(result['events'])} holiday entries to {OUT}")

if __name__ == "__main__":
    main()
