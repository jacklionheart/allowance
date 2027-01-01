# Allowance

An open-source, iPad-first household bank and allowance app for kids (**Gaia** and **Luca**, ages 7 and 5; scalable to 1–4 kids) and their parents — designed to grow into a self-hosted family hub on the home network.

## Try the prototype

Open [index.html](index.html) in Safari or Chrome, or serve locally to try on an iPad over Wi-Fi:

```bash
python3 -m http.server 8000
```

Visit `http://localhost:8000` (or `http://<your-mac>.local:8000` on an iPad).

## What it does

- **Family bank credit** — Kids build up a running credit balance (`$18.50`, `$14.00`). Approved chores and extra credit add straight to credit; weekly task caps reset on Monday while credit keeps growing. When a kid wants to buy something, a parent deducts the cost from their credit in **Parent view → Bank** instead of handing out cash.
- **Simple kid screens (ages 5 & 7)** — Landscape split-view Allowance Book with sleek icons, 1–2 word labels (`Dishes`, `Make bed`, `Toys`, `Music`), countable dots (`● ● ● ○ ○`), and one clear balance.
- **Goal picker (Pokémon TCGplayer + Amazon toys + Wishlist)** — Each kid's active purchase goal sits in their header with a visual progress bar filled directly by their credit:
  - **Pokémon cards (TCGplayer)** — visual type filters for a 5-year-old, real card art (`images.pokemontcg.io`), **Lightly Played (`LP`)** default condition with live `NM`/`LP`/`MP` pricing, optional live Pokémon search, and custom TCGplayer link entry.
  - **Amazon toys** — curated toy, book, and art picks plus paste an Amazon link or add any custom toy.
  - **Up next** — saved wishlist queue and custom goals.
- **Optional extra credit** — Reading a book, Feast Academy homework, or something else, with zero empty obligation slots.
- **Full 4-tab Parent view** (passcode `1234` or **Quick unlock**) — **Review** waiting work, **Tasks & goals** (add/edit/remove tasks, set prices and weekly limits), **Bank** (deduct purchases, 1-click buy goal, add credit, Bank history, start new week), and **Settings** (default card condition `LP`/`NM`/`MP`, paid vs unpaid-Heard music practice toggle, Lock Screen credit privacy).
- **Monochrome iPadOS Lock Screen preview** — Live-synced WidgetKit accessory widgets showing Sunburst/Crescent-Wave glyphs, goal progress rings, music status, and `$—` hidden amounts by default.

## Design principles & API notes

See [DESIGN.md](DESIGN.md) for the **Sunny Day** design system (crisp white + WCAG-verified color splashes, `Outfit` + `Plus Jakarta Sans` tabular typography, `1.75px` geometric icons, optional Cozy Evening mode), the iPadOS Lock Screen technical breakdown, and the TCGplayer & Amazon API reality check for the home server.

*(The four earlier exploratory prototypes that led to this synthesized design remain in git history at `9804a1b`.)*

## License

[MIT](LICENSE)
