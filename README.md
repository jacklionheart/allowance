# Allowance

An open-source, iPad-first household app for kids (**Gaia** and **Luca**, scalable to 1–4 kids) and their parents: weekly allowance, capped household tasks, optional extra credit (reading a book, Feast Academy homework), daily music practice, and Lock Screen glanceability — designed to grow into a self-hosted home server hub.

## Try the prototypes

Open [index.html](index.html) in Safari or Chrome, or serve locally to try on an iPad over Wi-Fi:

```bash
python3 -m http.server 8000
```

Visit `http://localhost:8000` (or `http://<your-mac>.local:8000` on an iPad).

| Prototype | Layout | Music practice stance | Lock Screen |
|---|---|---|---|
| [01-passbook-ledger.html](prototypes/01-passbook-ledger.html) | **The Allowance Book** — landscape split view + mint Extra pages | Paid work (capped daily) | Monochrome balances (`$—` by default) + waiting count |
| [02-week-board.html](prototypes/02-week-board.html) | **The Fridge Board** — Mon–Sun grid + bottom task magnet tray | Separate unpaid lilac minutes row | Circular practice rings (`G`/`L`) + today summary |
| [03-goal-shelf.html](prototypes/03-goal-shelf.html) | **The Goal Shelf** — portrait savings goals + weekly checklist | Unpaid one-tap check-in marked **Heard** (no timer/metronome) | Portrait monochrome goal/practice rings + status |
| [04-kitchen-counter.html](prototypes/04-kitchen-counter.html) | **The Kitchen Counter** — always-on Guided Access two-column station | Unpaid daily checkpoint button | Monochrome status fallback when asleep |

Each prototype works like a **family bank account** for Gaia (7) and Luca (5): approved tasks and optional extra credit (reading a book, Feast Academy homework) build up each kid's running credit balance, weekly task limits reset on Monday while credit keeps growing, and **Parent view → Bank** (passcode `1234` or Quick unlock) lets parents deduct purchases from credit and view Bank history alongside reviewing work, adding/editing tasks and prices, and configuring the monochrome iPadOS Lock Screen preview.

## Design principles

See [DESIGN.md](DESIGN.md) for the Sunny Day palette (all 37 text/surface pairs verified ≥ 4.5:1 WCAG AA), permitted token vocabulary, casual kid-friendly copy rules, and iPadOS Lock Screen technical breakdown.

## License

[MIT](LICENSE)
