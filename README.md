# Allowance

An open-source, iPad-first household app for allowance tracking, weekly task limits, and daily music practice — designed to grow into a self-hosted family hub on the home network.

## Try the prototypes

Open [index.html](index.html) in Safari or Chrome (or serve locally to test on an iPad on the same network):

```bash
python3 -m http.server 8000
```

Then visit `http://localhost:8000` (or `http://<your-mac>.local:8000` from an iPad).

| Prototype | Layout | Music practice stance | Lock Screen |
|---|---|---|---|
| [01-passbook-ledger.html](prototypes/01-passbook-ledger.html) | Landscape split-view passbook | Paid work ($0.50/day, capped 1/day) | Per-kid rectangular widgets + inline pending total |
| [02-week-board.html](prototypes/02-week-board.html) | Full-width Mon–Sun household grid | Unpaid row of daily minutes vs goal | 7-day geometric practice cells + circular rings |
| [03-practice-room.html](prototypes/03-practice-room.html) | Portrait music stand + metronome | Heard craft (parent marks Heard + note) | Live Activity practice timer + idle session widgets |
| [04-kitchen-counter.html](prototypes/04-kitchen-counter.html) | Always-on landscape Guided Access columns | Daily household checkpoint (no bonus) | Spend balance + practice status + waiting count |

Each prototype models a two-kid household (Gaia and Luca) with interactive chore logging, weekly cap enforcement, optional extra credit (reading a book, Feast Academy homework, or other self-directed effort with no empty obligation slots), parent review (passcode `1234` where gated), Day/Evening themes, and a live-synced monochrome iPadOS Lock Screen preview.

## Design principles

See [DESIGN.md](DESIGN.md) for the permanent design system, WCAG-checked color tokens, kitchen-distance typography scale, kid-respectful copy rules, iPadOS Lock Screen technical breakdown, and anti-slop laws.

## License

[MIT](LICENSE)
