#!/usr/bin/env python3
"""Offline quality checks for the DCG static website."""
from __future__ import annotations

import json
import re
import subprocess
import sys
import tempfile
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
SKIP_SCHEMES = {"http", "https", "mailto", "tel", "data", "javascript", "blob"}


class SiteParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=False)
        self.links: list[str] = []
        self.inline_scripts: list[tuple[str, str]] = []
        self._script_type = ""
        self._script_src = ""
        self._script_parts: list[str] = []
        self._in_script = False

    def handle_starttag(self, tag: str, attrs) -> None:
        values = dict(attrs)
        for key in ("href", "src"):
            value = values.get(key)
            if value:
                self.links.append(value)
        if tag.lower() == "script":
            self._script_type = (values.get("type") or "").lower()
            self._script_src = values.get("src") or ""
            self._script_parts = []
            self._in_script = True

    def handle_data(self, data: str) -> None:
        if self._in_script:
            self._script_parts.append(data)

    def handle_endtag(self, tag: str) -> None:
        if tag.lower() == "script" and self._in_script:
            if not self._script_src and self._script_type not in {
                "application/ld+json", "application/json", "application/manifest+json"
            }:
                source = "".join(self._script_parts).strip()
                if source:
                    self.inline_scripts.append((self._script_type, source))
            self._in_script = False


def local_target(page: Path, raw: str) -> Path | None:
    parsed = urlsplit(raw.strip())
    if parsed.scheme.lower() in SKIP_SCHEMES or parsed.netloc:
        return None
    path = unquote(parsed.path)
    if not path or path.startswith("#"):
        return None
    if path.startswith("/"):
        path = path.lstrip("/")
    target = (ROOT / page.parent / path).resolve()
    try:
        target.relative_to(ROOT.resolve())
    except ValueError:
        return None
    if target.is_dir():
        target = target / "index.html"
    return target


def main() -> int:
    errors: list[str] = []
    html_files = sorted(ROOT.glob("*.html"))
    if not html_files:
        errors.append("No HTML pages found.")

    local_js: set[Path] = set()
    for page in html_files:
        parser = SiteParser()
        try:
            parser.feed(page.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"{page.name}: HTML parse failed: {exc}")
            continue

        for raw in parser.links:
            target = local_target(page.relative_to(ROOT), raw)
            if target is None:
                continue
            if not target.exists():
                errors.append(f"{page.name}: broken local reference: {raw}")
            elif target.suffix.lower() == ".js":
                local_js.add(target)

        for index, (script_type, source) in enumerate(parser.inline_scripts, 1):
            if script_type and script_type not in ("module", "text/javascript", "application/javascript"):
                continue
            with tempfile.NamedTemporaryFile("w", suffix=".mjs", encoding="utf-8", delete=False) as handle:
                handle.write(source)
                temp_path = Path(handle.name)
            try:
                result = subprocess.run(
                    ["node", "--check", str(temp_path)],
                    text=True, capture_output=True, check=False
                )
                if result.returncode:
                    detail = (result.stderr or result.stdout).strip().splitlines()
                    errors.append(f"{page.name}: inline script {index} syntax error:\n" + "\n".join(detail[-8:] if detail else ["unknown error"]))
            finally:
                temp_path.unlink(missing_ok=True)

    for js_file in sorted(local_js):
        with tempfile.NamedTemporaryFile("w", suffix=".mjs", encoding="utf-8", delete=False) as handle:
            handle.write(js_file.read_text(encoding="utf-8"))
            temp_path = Path(handle.name)
        try:
            result = subprocess.run(
                ["node", "--check", str(temp_path)],
                text=True, capture_output=True, check=False
            )
            if result.returncode:
                detail = (result.stderr or result.stdout).strip().splitlines()
                errors.append(f"{js_file.relative_to(ROOT)}: syntax error:\n" + "\n".join(detail[-8:] if detail else ["unknown error"]))
        finally:
            temp_path.unlink(missing_ok=True)

    # Compile every Python automation without executing network collection jobs.
    for python_file in sorted((ROOT / "scripts").glob("*.py")):
        try:
            compile(python_file.read_text(encoding="utf-8"), str(python_file), "exec")
        except (OSError, SyntaxError) as exc:
            errors.append(f"{python_file.relative_to(ROOT)}: Python syntax error: {exc}")

    # Run deterministic, network-free regression tests for the news collectors.
    tests_dir = ROOT / "tests"
    if tests_dir.exists():
        result = subprocess.run(
            [sys.executable, "-m", "unittest", "discover", "-s", str(tests_dir), "-v"],
            cwd=ROOT, text=True, capture_output=True, check=False
        )
        if result.returncode:
            errors.append("News regression tests failed:\\n" + (result.stdout + result.stderr).strip())

    # A static Pages site must never contain server-side Supabase secrets.
    for source_file in sorted(set(html_files) | local_js):
        try:
            source = source_file.read_text(encoding="utf-8")
        except OSError as exc:
            errors.append(f"{source_file.relative_to(ROOT)}: cannot read source: {exc}")
            continue
        if re.search(r"sb_secret_[A-Za-z0-9_-]+|service_role\s*[:=]\s*['\"]", source, re.I):
            errors.append(f"{source_file.relative_to(ROOT)}: possible Supabase server secret in public source")

    for data_file in (ROOT / "data/news.json", ROOT / "data/car-news.json"):
        if not data_file.exists():
            errors.append(f"Missing data file: {data_file.relative_to(ROOT)}")
            continue
        try:
            payload = json.loads(data_file.read_text(encoding="utf-8"))
            if not isinstance(payload, dict) or not isinstance(payload.get("items"), list):
                errors.append(f"{data_file.relative_to(ROOT)}: expected an object with an items array")
                continue
            for index, item in enumerate(payload["items"], 1):
                if not isinstance(item, dict):
                    errors.append(f"{data_file.relative_to(ROOT)}: item {index} is not an object")
                    continue
                if not item.get("title") or not item.get("link") or not str(item["link"]).startswith("https://"):
                    errors.append(f"{data_file.relative_to(ROOT)}: item {index} is missing a title or HTTPS source link")
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"{data_file.relative_to(ROOT)}: invalid JSON: {exc}")

    # Validate the current-model specification database and its source links.
    specs_file = ROOT / "data/car-specs.json"
    if not specs_file.exists():
        errors.append("Missing data/car-specs.json")
    else:
        try:
            specs = json.loads(specs_file.read_text(encoding="utf-8"))
            spec_items = specs.get("items") if isinstance(specs, dict) else None
            if not isinstance(spec_items, list):
                errors.append("data/car-specs.json: expected an items array")
            else:
                seen_ids: set[str] = set()
                for index, item in enumerate(spec_items, 1):
                    if not isinstance(item, dict):
                        errors.append(f"data/car-specs.json: item {index} is not an object")
                        continue
                    item_id = str(item.get("id") or "")
                    if not item_id or not item.get("brand") or not item.get("model"):
                        errors.append(f"data/car-specs.json: item {index} is missing id, brand or model")
                    elif item_id in seen_ids:
                        errors.append(f"data/car-specs.json: duplicate id {item_id}")
                    seen_ids.add(item_id)
                    source = str(item.get("source") or "")
                    if not source.startswith("https://"):
                        errors.append(f"data/car-specs.json: item {index} has no HTTPS source")
                    price_value = item.get("priceValue")
                    if price_value is not None and not isinstance(price_value, (int, float)):
                        errors.append(f"data/car-specs.json: item {index} has a non-numeric priceValue")
                    if item.get("checked") and not re.fullmatch(r"\d{4}-\d{2}-\d{2}", str(item["checked"])):
                        errors.append(f"data/car-specs.json: item {index} has an invalid checked date")
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"data/car-specs.json: invalid JSON: {exc}")

    # Parse every remaining JSON data file too, even when it has a different schema.
    for data_file in sorted((ROOT / "data").rglob("*.json")):
        try:
            json.loads(data_file.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"{data_file.relative_to(ROOT)}: invalid JSON: {exc}")

    if errors:
        print("DCG site checks failed:")
        for error in errors:
            print(f" - {error}")
        return 1

    print(
        f"DCG site checks passed: {len(html_files)} HTML pages, "
        f"{len(local_js)} local JS files, inline module syntax and news JSON validated."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
