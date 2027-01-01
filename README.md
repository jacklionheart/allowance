# Allowance

An open-source, iPad-first household bank and allowance app for kids (**Gaia** and **Luca**, ages 7 and 5; scalable to 1–4 kids) and their parents — built as a **native SwiftUI iPadOS app + WidgetKit Lock Screen extension**, plus a companion web prototype and local home-server bridge.

## Native iPadOS App (SwiftUI + WidgetKit)

Requires **Xcode 16+** (iOS/iPadOS 17+) and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
xcodegen generate
open Allowance.xcodeproj
```

- **Run on iPad Simulator:** Select the `Allowance` scheme and any iPad Simulator, then press **⌘R** (or run `xcodebuild test -project Allowance.xcodeproj -scheme Allowance -destination "platform=iOS Simulator,name=iPad Pro 13-inch (M5)" CODE_SIGNING_ALLOWED=NO`).
- **Deploy to a real iPad:** Select your iPad and press **⌘R** — it signs cleanly out of the box with your wildcard `iOS Team Provisioning Profile: *`.
- **Enable live Lock Screen widget sync:** Once signed into your Apple Developer account in **Xcode → Settings → Accounts**, add the **App Groups** capability (`group.studio.loopflow.allowance`) to both `Allowance` and `AllowanceWidgets` under **Signing & Capabilities**. Then long-press the iPad Lock Screen → **Customize → Add Widgets → Allowance**.

### Project layout

- `Allowance/` — SwiftUI iPadOS app (`@Observable` store, Sunny Day + Cozy Evening palette, bundled `Outfit` + `Plus Jakarta Sans` fonts, Jobs / Goals / Extras / History views, 4-tab Parent view, in-app Lock Screen preview)
- `AllowanceWidgets/` — WidgetKit extension (`accessoryRectangular`, `accessoryCircular`, `accessoryInline` for iPadOS Lock Screen + `systemMedium` for Home Screen)
- `Shared/` — Shared `Codable` models (`AllowanceModels.swift`) and App Group `SnapshotStore.swift`
- `AllowanceTests/` — Swift unit tests for bank credit, weekly caps, deductions, weekly resets, TCGdex parsing, and Amazon URL helpers
- `project.yml` — XcodeGen specification

## Companion Web App & Home Server Bridge (Mac & iPad over Wi-Fi)

```bash
python3 server.py
```

Visit `http://localhost:8000` (or `http://<your-mac>.local:8000` on an iPad). Point the iPad app's **Parent view → Settings → Home server URL** at `http://<your-mac>.local:8000` to connect live Amazon search.

To enable **full live Amazon.com search** inside **Goals → Amazon**, start `server.py` with any supported Amazon search API key:

```bash
RAINFOREST_API_KEY=... python3 server.py
# or SERPAPI_API_KEY=... python3 server.py
# or CANOPY_API_KEY=... python3 server.py
```

Pokémon card search works live out of the box with zero API keys via [TCGdex](https://tcgdex.dev) (complete English card catalog with real card artwork, daily TCGplayer USD pricing, Lightly Played default, and direct TCGplayer product links).

## What it does

- **Family bank credit** — Kids build up a running credit balance (`$18.50`, `$14.00`). Approved chores and extra credit add straight to credit; weekly task caps reset on Monday while credit keeps growing. When a kid wants to buy something, a parent deducts the cost from their credit in **Parent view → Bank** instead of handing out cash.
- **Simple kid screens (ages 5 & 7)** — Split-view Allowance Book with sleek icons, 1–2 word labels (`Dishes`, `Make bed`, `Toys`, `Music`), countable dots (`● ● ● ○ ○`), and one clear balance.
- **Goal picker (Pokémon TCGplayer + Amazon toys + Wishlist)** — Each kid's active purchase goal sits in their header with a visual progress bar filled directly by their credit:
  - **Pokémon cards (TCGplayer)** — single name search (no cluttered filters; `"Gengar EX"`, `"Charizard"`, etc. search the full 20,000+ English card database live via TCGdex), real card art, **Lightly Played (`LP`)** default condition with live `NM`/`LP`/`MP` pricing, direct TCGplayer product links, and custom link entry.
  - **Amazon** — full search bar wired to `/api/amazon/search` in [server.py](server.py) (Rainforest API, SerpApi, or Canopy API for live Amazon.com results with photos, prices, and ratings), with a built-in kid catalog and paste-link fallback when running without an API key.
  - **Up next** — saved wishlist queue and custom goals.
- **Optional extra credit** — Reading a book, Feast Academy homework, or something else, with zero empty obligation slots.
- **Full 4-tab Parent view** (passcode `1234` or **Quick unlock**) — **Review** waiting work, **Tasks & goals** (add/edit/remove tasks, set prices and weekly limits), **Bank** (deduct purchases, 1-click buy goal, add credit, Bank history, start new week), and **Settings** (default card condition `LP`/`NM`/`MP`, paid vs unpaid-Heard music practice toggle, Lock Screen credit privacy, home server URL).
- **iPadOS Lock Screen widgets** — Monochrome vibrancy WidgetKit widgets showing Sunburst/Crescent-Wave glyphs, goal progress rings, music status, and `$—` hidden amounts by default, plus an in-app Lock Screen preview.

## Design principles & API notes

See [DESIGN.md](DESIGN.md) for the **Sunny Day** design system (crisp white + WCAG-verified color splashes, `Outfit` + `Plus Jakarta Sans` tabular typography, `1.75px` geometric icons, optional Cozy Evening mode), the iPadOS Lock Screen technical breakdown, and the TCGplayer & Amazon API reality check for the home server.

*(The four earlier exploratory prototypes that led to this synthesized design remain in git history at `9804a1b`.)*

## License

[MIT](LICENSE)
