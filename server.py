#!/usr/bin/env python3
"""Local household server for Allowance.

Serves the iPad web app over LAN and bridges live Amazon product search
through a configured API provider (Rainforest API, SerpApi, or Canopy API).
Zero third-party Python dependencies required.

Usage:
    python3 server.py
    RAINFOREST_API_KEY=... python3 server.py
    SERPAPI_API_KEY=... python3 server.py
    CANOPY_API_KEY=... python3 server.py
"""

from __future__ import annotations

import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent
PORT = int(os.environ.get("PORT", "8000"))
CACHE_TTL_SECONDS = 3600

_amazon_cache: dict[str, tuple[float, dict[str, Any]]] = {}


def _amazon_provider() -> tuple[str | None, str | None]:
    for provider, env_var in (
        ("rainforest", "RAINFOREST_API_KEY"),
        ("serpapi", "SERPAPI_API_KEY"),
        ("canopy", "CANOPY_API_KEY"),
    ):
        key = os.environ.get(env_var, "").strip()
        if key:
            return provider, key
    return None, None


def _http_get_json(url: str, headers: dict[str, str] | None = None, timeout: float = 12.0) -> Any:
    req = urllib.request.Request(url, headers=headers or {"User-Agent": "AllowanceHomeServer/1.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def _parse_price(raw: Any) -> float | None:
    if raw is None:
        return None
    if isinstance(raw, (int, float)):
        return round(float(raw), 2) if raw > 0 else None
    if isinstance(raw, dict):
        return _parse_price(raw.get("value") or raw.get("extracted") or raw.get("raw"))
    s = "".join(ch for ch in str(raw) if ch.isdigit() or ch == ".")
    if not s:
        return None
    try:
        v = float(s)
        return round(v, 2) if v > 0 else None
    except ValueError:
        return None


def _search_rainforest(query: str, api_key: str) -> list[dict[str, Any]]:
    params = urllib.parse.urlencode(
        {
            "api_key": api_key,
            "type": "search",
            "amazon_domain": "amazon.com",
            "search_term": query,
        }
    )
    data = _http_get_json(f"https://api.rainforestapi.com/request?{params}")
    items = []
    for row in data.get("search_results", [])[:20]:
        price = _parse_price(row.get("price") or (row.get("prices") or [None])[0])
        asin = row.get("asin") or ""
        title = (row.get("title") or "").strip()
        if not title or price is None:
            continue
        items.append(
            {
                "id": f"amz-{asin or len(items)}",
                "asin": asin,
                "name": title,
                "price": price,
                "img": row.get("image") or "",
                "rating": row.get("rating"),
                "reviews": row.get("ratings_total"),
                "prime": bool(row.get("is_prime")),
                "url": row.get("link") or (f"https://www.amazon.com/dp/{asin}" if asin else ""),
            }
        )
    return items


def _search_serpapi(query: str, api_key: str) -> list[dict[str, Any]]:
    params = urllib.parse.urlencode(
        {
            "engine": "amazon",
            "amazon_domain": "amazon.com",
            "k": query,
            "api_key": api_key,
        }
    )
    data = _http_get_json(f"https://serpapi.com/search.json?{params}")
    items = []
    for row in data.get("organic_results", [])[:20]:
        price = _parse_price(row.get("extracted_price") or row.get("price"))
        asin = row.get("asin") or ""
        title = (row.get("title") or "").strip()
        if not title or price is None:
            continue
        items.append(
            {
                "id": f"amz-{asin or len(items)}",
                "asin": asin,
                "name": title,
                "price": price,
                "img": row.get("thumbnail") or "",
                "rating": row.get("rating"),
                "reviews": row.get("reviews"),
                "prime": bool(row.get("is_prime") or row.get("prime")),
                "url": row.get("link_clean") or row.get("link") or (f"https://www.amazon.com/dp/{asin}" if asin else ""),
            }
        )
    return items


def _search_canopy(query: str, api_key: str) -> list[dict[str, Any]]:
    params = urllib.parse.urlencode({"searchTerm": query, "domain": "US"})
    data = _http_get_json(
        f"https://rest.canopyapi.co/api/amazon/search?{params}",
        headers={"API-KEY": api_key, "User-Agent": "AllowanceHomeServer/1.0"},
    )
    results = (
        data.get("data", {})
        .get("amazonProductSearchResults", {})
        .get("productResults", {})
        .get("results", [])
    )
    items = []
    for row in results[:20]:
        price = _parse_price(row.get("price"))
        asin = row.get("asin") or ""
        title = (row.get("title") or "").strip()
        if not title or price is None:
            continue
        items.append(
            {
                "id": f"amz-{asin or len(items)}",
                "asin": asin,
                "name": title,
                "price": price,
                "img": row.get("mainImageUrl") or "",
                "rating": row.get("rating"),
                "reviews": row.get("ratingsTotal"),
                "prime": bool(row.get("isPrime")),
                "url": row.get("url") or (f"https://www.amazon.com/dp/{asin}" if asin else ""),
            }
        )
    return items


def search_amazon(query: str) -> dict[str, Any]:
    provider, key = _amazon_provider()
    if not provider or not key:
        return {"configured": False, "provider": None, "items": []}

    cache_key = f"{provider}:{query.lower().strip()}"
    cached = _amazon_cache.get(cache_key)
    if cached and (time.time() - cached[0]) < CACHE_TTL_SECONDS:
        return cached[1]

    if provider == "rainforest":
        items = _search_rainforest(query, key)
    elif provider == "serpapi":
        items = _search_serpapi(query, key)
    else:
        items = _search_canopy(query, key)

    result = {"configured": True, "provider": provider, "items": items}
    _amazon_cache[cache_key] = (time.time(), result)
    return result


class AllowanceHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args: Any, **kwargs: Any) -> None:
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def _send_json(self, status: int, payload: dict[str, Any]) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        parsed = urllib.parse.urlparse(self.path)
        if parsed.path == "/api/config":
            provider, _ = _amazon_provider()
            self._send_json(200, {"amazonLive": provider is not None, "provider": provider})
            return

        if parsed.path == "/api/amazon/search":
            qs = urllib.parse.parse_qs(parsed.query)
            query = (qs.get("q") or [""])[0].strip()
            if not query:
                self._send_json(400, {"error": "Missing query parameter q", "items": []})
                return
            try:
                self._send_json(200, search_amazon(query))
            except (urllib.error.URLError, TimeoutError, ValueError, KeyError) as exc:
                self._send_json(502, {"configured": True, "error": str(exc), "items": []})
            return

        super().do_GET()


def main() -> None:
    provider, _ = _amazon_provider()
    server = ThreadingHTTPServer(("0.0.0.0", PORT), AllowanceHandler)
    print(f"Allowance server running at http://localhost:{PORT}")
    if provider:
        print(f"Live Amazon search enabled via {provider}")
    else:
        print("Amazon live search: not configured (set RAINFOREST_API_KEY, SERPAPI_API_KEY, or CANOPY_API_KEY)")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nShutting down.")


if __name__ == "__main__":
    main()
