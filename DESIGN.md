# Allowance Design

This document sets the design direction for **Allowance** (`jacklionheart/allowance`). It says what the app is for, which visual vocabulary is allowed, how the colors pass contrast checks, how it should sound, what iPadOS really allows on the Lock Screen, and how the four prototypes differ.

The look is **Sunny Day**: a crisp white page with warm, joyful splashes of color, airy whitespace, crisp refined shapes and clean, friendly type. Picture a sleek modern kids' studio: Scandinavian stationery meets Charley Harper geometric craft. Vibrant, purposeful color on clean white, with zero toddler or cartoon puffiness. **Cozy Evening** is an optional dim mode for bedtime. Sunny Day is always the default and the hero.

---

## 1. Framing and purpose

Allowance is an open-source, iPad-first household app for kids and their parents. It starts with **Gaia** and **Luca** and works for 1–4 kids. It lives on a shared iPad in the kitchen. Kids walk up to it, tap what they did and see their week's tasks and their bank credit. Parents review and approve from the same iPad or their own phones.

It does five jobs:

1. **Family bank account.** Each kid has a **running credit balance** (e.g., Gaia `$18.50`, Luca `$14.00`), like a family bank account. No physical cash changes hands. Approved tasks and approved extra credit **add** to the balance, which carries over week to week and keeps growing. When a kid wants something (a LEGO set, a book, ice cream), they ask a parent. The parent buys it and **deducts the cost** in Parent view → Bank, which records a dated purchase such as `-$6.50 · Sketchbook`. Parents can also add an optional deposit (birthday money, a base allowance). Money is always shown exactly, in tabular numerals.
2. **Capped household tasks.** Each task has a value and a **weekly limit** ("Unload the dishwasher, 50¢, up to 5 times a week"). Weekly limits **reset each Monday**: every task's dots start fresh, while each kid's bank credit stays. Once a task hits its limit it shows as **Full for this week**. This is a calm, positive state, not an error. Limits stop kids from grinding one task and keep the family budget predictable.
3. **Optional extra credit.** This covers things like **reading a book**, **Feast Academy homework**, or a parent-defined **Other**. Extra credit is always optional. There are no empty slots, no "0 of 3 done" and no missing-it warnings. When nothing is logged, the area is simply quiet.
4. **Daily music practice.** Each kid has their own instrument and daily goal. Each prototype tests a different idea of how practice relates to money (see §9).
5. **Lock Screen glanceability.** A parent or kid should be able to see today's state without unlocking the iPad: whose practice is done, what's waiting for review, each kid's credit balance. This has to stay within what iPadOS actually supports (see §7).

**Built for a 5- and a 7-year-old.** Luca is 5 and an early reader or not yet reading. Gaia is 7 and reads at a first- or second-grade level. The kid-facing screen is designed for them, not for parents. The kid screen shows pictures, dots and one number. Sentences, Bank history, math and settings belong in **Parent view** (§9.1). This rule overrides any other guidance about the kid screen (see §2, principle 1).

**Future growth:** Allowance is the first room of a self-hosted **home server hub**. The data model and sync are local-first: the iPad app talks to a small server on the home network. The design system should stretch to later modules (family calendar, meal plan, shared lists) without a redesign. That is why colors are tokens by role, not by screen.

---

## 2. Core principles

1. **Simple enough for a 5- and 7-year-old.** This rule wins any conflict on the kid screen.
   - **Zero sentences on the kid's main screen.** Labels are 1–2 words: `Dishes`, `Make bed`, `Toys`, `Music`, `Read a book`, `Feast Academy`, `All done`.
   - **Picture and countable dots first.** Every task is an icon plus its label plus open circles (`● ● ● ○ ○`). A 5-year-old counts the open circles to see how many are left. Never stack subtitles like `"50¢ each · up to 5 a week · 3 of 5"`.
   - **One big number per kid.** Show their bank credit (`$18.50`) and nothing beside it. Purchases, deposits, earning math, full ledgers and configuration live in **Parent view**, or behind a quiet `See more` tap.
   - **Minimal, quiet chrome.** Lock Screen, Parent view and theme controls are small and subtle, so 90% of the screen belongs to Gaia and Luca.
2. **White page, happy splashes.** The canvas is crisp white. Color shows up in deliberate, generous splashes that carry meaning: a kid's header, a category chip, a celebration. Color is never wallpaper. If everything is colorful, nothing stands out.
3. **Read it from across the kitchen.** A 5-year-old two meters away should know whose column is whose and what's left, from color, shape and size before they read any words. Primary kid controls are at least 56px, and the key numbers are big.
4. **Refined to the touch, sharp in meaning.** Corners are gently rounded, shapes are crisp and taps respond with a smooth, subtle press. Numbers, limits and states are still exact and honest: `$4.50`, `● ● ● ○ ○`, `All done`. Kids see dots; Parent view also spells out `3 of 5`.
5. **Optional means optional.** Extra credit and bonus effort add to the week. Their absence never takes anything away visually or with words. No empty checkboxes waiting to shame anyone.
6. **Encourage, never manipulate.** Warm praise for real effort. No streak-loss guilt, no loot boxes, no fake XP, no sibling leaderboards, no countdown pressure. Each kid is compared only to their own week.
7. **Parents approve, kids own.** Kids log their own work. Parents review it quickly and kindly. "Waiting for a grown-up" is a normal, friendly state, not a locked gate.
8. **Honest about the platform.** The Lock Screen, widgets and live updates are designed around what iPadOS really does (monochrome vibrancy, push budgets, no StandBy on iPad). We don't fake it in mockups.

---

## 3. Permitted vocabulary

Everything below is the full allowed vocabulary. A lint pass (CSS and SwiftUI token checks) rejects any font, size, radius, shadow, duration or color that isn't listed here.

```permitted
# ---------- Type families (Google Fonts) ----------
font.display      = "Outfit"             # weights 500, 600 only
font.ui           = "Plus Jakarta Sans"  # weights 400, 500, 600, 700
font.numeric      = "Plus Jakarta Sans" + font-variant-numeric: tabular-nums lining-nums
fallback.display  = "Outfit", "Plus Jakarta Sans", system-ui, sans-serif
fallback.ui       = "Plus Jakarta Sans", system-ui, sans-serif
forbidden.fonts   = any serif, any monospace in UI, any second display face, any weight 800+

# ---------- Type scale (px, line-height) ----------
type.hero         = 56 / 60   Outfit 600             # kid name on station, credit balance
type.display      = 40 / 44   Outfit 600             # screen titles
type.title        = 28 / 34   Outfit 500             # section headers
type.headline     = 22 / 28   Plus Jakarta Sans 700  # task names on kid buttons
type.body-lg      = 20 / 28   Plus Jakarta Sans 500  # kid-facing body
type.body         = 17 / 24   Plus Jakarta Sans 400  # parent-facing body
type.label        = 15 / 20   Plus Jakarta Sans 600  # chips, buttons (sentence case)
type.caption      = 14 / 20   Plus Jakarta Sans 500  # minimum size anywhere
type.money-xl     = 64 / 68   Plus Jakarta Sans 700 tabular
type.money        = 28 / 32   Plus Jakarta Sans 700 tabular
type.timer        = 72 / 76   Plus Jakarta Sans 600 tabular
text.transform    = none      # no uppercase, ever
letter-spacing    = 0 | -0.01em (display sizes only)

# ---------- Spacing (4px base) ----------
space = 4, 8, 12, 16, 20, 24, 32, 40, 56, 72

# ---------- Radii ----------
radius.sm   = 8     # small chips, inputs
radius.md   = 12    # buttons, list rows
radius.lg   = 16    # panels, sheets
radius.xl   = 20    # kid columns, hero panels
radius.pill = 999   # ONLY small toggle chips and dots (Heard, day dots); never large pills or stretched oval avatars

# ---------- Elevation (warm, soft) ----------
shadow.none  = none
shadow.soft  = 0 1px 2px rgba(60,40,20,.06), 0 4px 12px rgba(60,40,20,.06)
shadow.lift  = 0 2px 4px rgba(60,40,20,.08), 0 10px 24px rgba(60,40,20,.10)
shadow.press = inset 0 2px 0 rgba(60,40,20,.08)
border.hair  = 1px solid #ECE8E2
max.depth    = 1   # one surface level on top of canvas; no card-in-card

# ---------- Touch targets ----------
target.min        = 48 x 48
target.kid        = 56 x 56 minimum; kid primary buttons 72+ tall
target.gap        = >= 12 between adjacent targets

# ---------- Motion ----------
ease.soft    = cubic-bezier(.2, .8, .2, 1)
ease.overshoot = forbidden   # no rubbery or springy rebound
dur.tap      = 120ms    # scale .98 on press, ease.soft
dur.settle   = 220ms
dur.sheet    = 320ms
dur.celebrate= 900ms max, once, never looping
reduce-motion= fades only, no scale/translate

# ---------- Color tokens (see §4 for hex + contrast) ----------
canvas.white, canvas.desk, canvas.line
ink.strong, ink.soft
kid.coral.{fill,wash,ink}    # Gaia
kid.sky.{fill,wash,ink}      # Luca
kid.meadow.{fill,wash,ink}   # kid 3
kid.marigold.{fill,wash,ink} # kid 4
domain.chores.{fill,wash,ink}
domain.music.{fill,wash,ink}
domain.extra.{fill,wash,ink}
domain.money.{fill,wash,ink}
state.done.{wash,ink}
state.waiting.{wash,ink}
state.full.{wash,ink}
state.nudge.{wash,ink}
evening.{ground,surface,ink,ink-soft,coral,sky}
```

---

## 4. Bright white & splashes of color (palette & contrast)

**How contrast was calculated:** WCAG 2.x relative luminance (sRGB linearized), ratio `(L1 + 0.05) / (L2 + 0.05)`. Every **text** pairing passes **≥ 4.5:1**. The **fill** colors are bright splash colors for shapes, icons, avatars and progress. They are never used for text on white. When text sits on a fill, it is always `ink.strong`, and that pairing is listed too.

Each splash comes in three tones:

- **fill:** the bright splash
- **wash:** a soft sunlit tint used for backgrounds
- **ink:** the readable deep tone used for text

### 4.1 Ground & neutral ink

| Token | Hex | Role | Luminance |
|---|---|---|---|
| `canvas.white` | `#FFFFFF` | Primary canvas | 1.000 |
| `canvas.desk` | `#FAF9F6` | Warm off-white behind panels, sheets | 0.947 |
| `canvas.line` | `#ECE8E2` | Hairlines only (non-text) | — |
| `ink.strong` | `#252329` | Primary text | 0.0176 |
| `ink.soft` | `#5F5B66` | Secondary text | 0.109 |

| Pair | Ratio | Passes |
|---|---|---|
| `ink.strong` on white | **15.5:1** | AAA |
| `ink.strong` on desk | **14.8:1** | AAA |
| `ink.soft` on white | **6.6:1** | AA |
| `ink.soft` on desk | **6.3:1** | AA |

### 4.2 Kid identity splashes

Each kid's color sits on their avatar, column header wash, name and their own progress dots. Kids are also identified by name and by an avatar shape (Gaia is a sun, Luca is a moon-wave, and so on), so color is never the only cue.

| Kid | Token | Fill | Wash | Ink | Ink on white | Ink on wash | `ink.strong` on fill |
|---|---|---|---|---|---|---|---|
| **Gaia** (Sunny Coral) | `kid.coral` | `#FF7850` | `#FFE8E0` | `#A02810` | **7.5:1** | **6.4:1** | **6.0:1** |
| **Luca** (Bright Sky) | `kid.sky` | `#48A8F0` | `#E0F0FF` | `#1050A0` | **7.8:1** | **6.8:1** | **6.0:1** |
| Kid 3 (Meadow) | `kid.meadow` | `#58C878` | `#E0F8E8` | `#186830` | **6.9:1** | **6.1:1** | **7.4:1** |
| Kid 4 (Marigold) | `kid.marigold` | `#F8B820` | `#FFF0C8` | `#805000` | **6.8:1** | **6.1:1** | **8.8:1** |

`ink.soft` on kid washes (for secondary lines inside a kid's header) passes too: coral wash 5.6:1, sky wash 5.7:1, meadow wash 5.9:1, marigold wash 5.8:1.

### 4.3 Activity / domain splashes

Each domain has a color and an icon, always together.

| Domain | Icon | Token | Fill | Wash | Ink | Ink on white | Ink on wash | `ink.strong` on fill |
|---|---|---|---|---|---|---|---|---|
| **Chores / Tasks** | broom-and-check | `domain.chores` (Sunshine) | `#FFE048` | `#FFF8D0` | `#706000` | **6.2:1** | **5.8:1** | **11.8:1** |
| **Music practice** | two eighth notes | `domain.music` (Lilac) | `#B098F0` | `#F0E8FF` | `#6038B0` | **7.8:1** | **6.6:1** | **6.4:1** |
| **Extra credit** | open book | `domain.extra` (Mint) | `#40C8B0` | `#D8F8F0` | `#106860` | **6.6:1** | **5.9:1** | **7.5:1** |
| **Money / Rewards** | round coin | `domain.money` (Berry) | `#F070B0` | `#FFE0F0` | `#A01860` | **7.5:1** | **6.2:1** | **5.7:1** |

`ink.soft` on domain washes: sunshine 6.2:1, lilac 5.6:1, mint 5.9:1, berry 5.4:1.

**Kid color versus domain color:** a kid's color frames their space (column, header, avatar). Domain colors mark the things inside it (chips, icons, row washes). A domain wash never fills a whole kid column, and a kid wash never fills a domain chip.

### 4.4 Semantic states

| State | Token | Wash | Ink | Ratio | Pairing |
|---|---|---|---|---|---|
| **Done / Approved** | `state.done` | `#E0F8E8` | `#186830` | **6.1:1** | round checkmark |
| **Waiting for a grown-up** | `state.waiting` | `#FFF0C8` | `#805000` | **6.1:1** | small clock |
| **Full for this week** | `state.full` | `#F0F0F0` | `#5F5B66` | **5.8:1** | filled ring, "5 of 5" |
| **Gentle nudge / problem** | `state.nudge` | `#FFE0D8` | `#A02810` | **6.0:1** | soft speech bubble (never a red ✕) |

Every state also has an icon and words. Color alone never carries meaning, which keeps it readable for color-blind viewers.

### 4.5 Cozy Evening (optional bedtime mode)

A warm, low-glare dark mode for after dinner. It is dim and brown-black, never blue-black, and the splashes are softened.

| Token | Hex | Role |
|---|---|---|
| `evening.ground` | `#201810` | Canvas |
| `evening.surface` | `#302820` | Panels |
| `evening.ink` | `#F8F0E0` | Primary text |
| `evening.ink-soft` | `#C8B8A8` | Secondary text |
| `evening.coral` | `#FF9878` | Gaia accent and text |
| `evening.sky` | `#88C8F8` | Luca accent and text |

| Pair | Ratio |
|---|---|
| ink on ground | **15.4:1** |
| ink on surface | **12.8:1** |
| ink-soft on ground | **9.1:1** |
| ink-soft on surface | **7.5:1** |
| coral on surface | **6.9:1** |
| sky on surface | **8.0:1** |

The other splash colors get evening variants the same way: lighten the fill until it passes ≥ 4.5:1 on `evening.surface`. Each variant must be verified in the token test suite before it ships.

---

## 5. Typography, softness & legibility at a distance

**Display: Outfit (500/600).** A sleek, friendly geometric sans. Its clean circles and simple single-story shapes are easy for early readers to recognize, and it looks modern rather than babyish. Outfit is used only for kid names, screen titles, section headers and the credit balance. It is never used for paragraphs.

**UI: Plus Jakarta Sans (400–700).** A crisp, warm sans with open counters and generous x-height. It stays readable at 14px for parents and looks sharp at 22px on kid buttons. Use lighter, crisper weights: 600/700 for emphasis, never 800. **Every money amount, count and timer uses `tabular-nums lining-nums`** so `$4.50` and `$14.50` line up and a running practice timer doesn't jiggle. Before locking the choice in, confirm that the self-hosted Plus Jakarta Sans build includes the `tnum` feature.

**Kitchen-counter sizes** (assuming a 10.9–13" iPad viewed from 1–2 m):

| Use | Minimum |
|---|---|
| Kid name on station | 56px Outfit 600 |
| Task name on kid button | 22px Plus Jakarta Sans 700 |
| Credit balance | 64px tabular |
| Practice timer | 72px tabular |
| Anything a kid must read | 20px |
| Anything at all | 14px |

**Why this works for early readers:**

- Sentence case only. Kids learn lowercase first, and ALL CAPS erases word shapes.
- Short lines: at most 40 characters on kid-facing text.
- An icon before every task name, so pre-readers can match by picture.
- Numbers written the way kids say them: `3 of 5`, not `3/5`, and `$4.50`, not `4.5`.
- No hyphenation, no justified text, no italics for meaning.

---

## 6. Voice & casual warm copy

The voice sounds like a kind grown-up at the kitchen counter: warm, casual, specific and honest. It is never a bank statement, and it never sounds like a kids' TV host yelling "AWESOME!!!"

Rules:

- Praise the effort, not the kid's worth.
- State limits plainly.
- Never guilt.
- Exclamation points are allowed, but at most one per screen.
- Emoji don't appear in the interface text. Our own icons do that job.

| Moment | Say this | Not this |
|---|---|---|
| Kid opens station | "Hi Gaia! Here's your week." | "Welcome back, superstar!!! 🌟🌟" / "Account summary: Gaia" |
| Logging a task | "Dishes done. Nice work." | "TASK COMPLETED +50 XP!" / "Transaction recorded." |
| Waiting for review | "Waiting for a grown-up to check." | "Pending approval." / "Locked until a parent approves!" |
| Weekly limit reached | "Dishes are full for this week. Thanks for all the help!" | "Limit reached. Cannot add." / "Max out other tasks to earn more!" |
| No extra credit yet | *(nothing; the area stays quiet)* | "0 of 3 extra credit done" / "Don't forget your extra credit!" |
| Extra credit: reading | "Finished a book? Tell us which one." | "Complete reading requirement." |
| Extra credit: Feast Academy | "Feast Academy chapter done. That's real thinking." | "Homework module logged." |
| Extra credit: Other | "Something else you're proud of?" | "Submit additional activity." |
| Music: start | "Ready to play? Tap start when you are." | "Practice session initiated." |
| Music: done today | "15 minutes on piano today. Sounds lovely." | "Daily goal achieved! Don't break your streak!" |
| Music: missed yesterday | *(yesterday just shows as a blank dot)* | "You lost your 12-day streak 😢" |
| Music: parent heard it | "Dad heard it: 'The left hand's getting smooth.'" | "Parent verification complete." |
| Parent review | "Luca logged 3 things. Look them over?" | "3 items require action." |
| Parent sends back | "Let's redo this one together: the towels need folding." | "Rejected." |
| Credit balance | "Your bank: $18.50." | "Balance: 18.5" / "You're RICH!" |
| Buying something | "Sketchbook bought. $6.50 came out of your bank." | "Transaction debited." / "You spent it all!" |
| Week wraps up | "New week! Tasks are fresh again. Your bank stays." | "Week reset. Previous data archived." |

---

## 7. iPad Lock Screen architecture & reality check

What iPadOS **really** supports, and how we design around it:

- **Lock Screen widgets (iPadOS 17+).** Supported families are `accessoryCircular`, `accessoryRectangular` and `accessoryInline`. The system renders them in **vibrant (monochrome) mode**: our colors are replaced by the system's tinted translucency. **Kid splash colors will not show on the Lock Screen.** Identity has to come from shapes and text: the avatar glyph, the initial "G" / "L", filled versus open rings. Every Lock Screen mockup in the prototypes must be drawn in monochrome.
  - Circular: one kid's practice ring plus their initial.
  - Rectangular: "Gaia ✓ piano · Luca 10 of 20 min · 2 waiting".
  - Inline: "2 things waiting for review".
- **Home Screen widgets** can use full color (`systemSmall` / `systemMedium` / `systemLarge`). This is where the Sunny Day splashes appear outside the app.
- **Widget refresh is budgeted.** WidgetKit timelines refresh roughly a few dozen times a day, at the system's discretion. The widget reads a shared App Group snapshot that the app writes on every change. It may also do a short fetch from the home server during a timeline reload. It is **glanceable, not real-time**. We show "as of 4:10" when freshness matters.
- **Live Activities (iPad, iPadOS 17+)** appear on the Lock Screen. iPad has no Dynamic Island. We use exactly one: an active **practice timer**. It runs while a kid is practicing and ends when they stop. An activity can be active for up to about 8 hours and stays visible for a limited time after it ends. We don't run a permanent "family status" Live Activity. That would misuse the feature, and the system would end it anyway.
- **Remote updates require APNs.** The home server cannot push to a Lock Screen widget or Live Activity directly on the LAN.
  - **Local-only mode:** updates come from the app itself while it's running (Guided Access keeps it in the foreground) plus normal widget timeline reloads.
  - **Optional relay mode:** the home server sends APNs pushes through an Apple developer key. It's opt-in and documented, and the server only sends minimal payloads (counts, not names or amounts where avoidable).
- **No StandBy on iPad.** StandBy is iPhone-only. The always-on kitchen experience is **the app itself in Guided Access**: locked to Allowance, with Auto-Lock set to Never in the Guided Access options, and parent areas protected by a passcode or Face ID inside the app.
- **Privacy on the Lock Screen.** Allowance amounts are hidden on the Lock Screen by default (shown as "$—"). Parents can turn them on. Counts and practice status are fine to show.

---

## 8. Design guardrails (what we keep out)

**Kept out:**

- Generic SaaS dashboards: purple-to-blue gradients, dark glassmorphism, stat-card grids, hero charts.
- **Side-stripe accent bars** on cards or rows. Use a wash or an icon instead.
- **Uppercase micro-kickers** ("TODAY'S TASKS") or any `text-transform: uppercase`.
- **Nested card soup.** One surface level on the canvas, at most. Group with space and washes, not with boxes inside boxes.
- **Manipulative patterns:** streak-loss guilt, "you'll lose…", countdown pressure, variable-reward loot boxes, fake XP or levels, confetti on every tap, sibling leaderboards or rankings, red badge counts aimed at kids.
- **Empty obligation slots** for optional work.
- Any text below **4.5:1**, any text on a bright fill other than `ink.strong`, and any meaning carried by color alone.
- Stock "AI sparkle" glyphs used as decoration. Stock clip-art and 3D blob mascots. More than one display face. Any serif.
- **Toddler puffiness:** chunky picture-book stickers, cartoon smiley faces, thick offset sticker shadows, blobby shapes, giant pills, stretched oval avatars, rubbery overshoot motion.

**Welcomed:**

- **Joyful color splashes** with meaning: kid washes, domain chips, a big sunshine coin for the credit balance.
- **Refined geometry:** 8 / 12 / 16 / 20px corners, true circles, `999` only for small toggle chips and dots, airy whitespace and Charley Harper–style geometric craft shapes in empty areas.
- **Sleek fine-line SVG icons:** one family, 1.75px stroke with a subtle tonal accent fill (a crisp geometric sun starburst for Gaia, a refined crescent-wave for Luca, notes, book, broom, coin, check, clock, bag for purchases). No faces.
- **Warm, small celebrations:** a check that draws in and settles into a meadow dot, a coin sliding into the kid's bank on approval, one 900ms moment when the practice goal is reached. Taps scale to .98 on `cubic-bezier(.2, .8, .2, 1)`. All of them respect Reduce Motion.
- **Scandinavian stationery touches:** clean flat color blocks, precise layered geometric shapes on headers, paper-grain texture at ≤ 3% opacity on washes only.

---

## 9. Prototype exploration plan (4 distinct UI/UX directions)

All four prototypes share these requirements:

- Sunny Day tokens from §3–§4.
- **Gaia** (coral, sun avatar) and **Luca** (sky, moon-wave avatar).
- **The kid-screen rule from §2.1:** 1–2 word labels, an icon plus countable dots (`● ● ● ○ ○`), one big credit balance per kid, no sentences and quiet chrome. Prices, `n of max` counts, purchases and Bank history appear only in Parent view.
- The **bank model** (§1): approvals add to a running credit balance, parents deduct purchases, and task dots reset each Monday while credit stays.
- Capped tasks whose dots fill in and then settle into **All done**. Parent view calls this "Full for this week".
- An optional **Extra credit** area (`Read a book` · `Feast Academy` · `Other`) that stays quiet when nothing is logged.
- The full **Parent view** (§9.1).
- A **monochrome Lock Screen preview** panel showing the accessory widgets (and, where relevant, the practice Live Activity) as iPadOS would really render them.

Each prototype tests a different **music practice stance**.

### 9.1 Parent view (shared by every prototype)

A dedicated, calm space for grown-ups, on white with `type.body` and no kid splashes beyond small avatars. It is gated lightly: passcode `1234` in prototypes, Face ID or the device passcode in production. It has four clear jobs:

1. **Review queue.** Approve or gently send back waiting tasks, extra credit and music practice. Each approval adds its value to the kid's credit balance. For extra credit, parents set or edit the amount, especially on custom "Other" items.
2. **Add & edit tasks.** Add a task (name, price, weekly cap, assigned to Gaia / Luca / both). Edit prices and weekly limits on existing tasks, edit each kid's daily practice minute goal, and archive or remove tasks.
3. **Bank: deduct purchases & history.** See Gaia's and Luca's credit balances. **Deduct a purchase** from one kid's credit (amount plus a short note, recorded as `-$6.50 · Sketchbook`), optionally **add credit** (birthday money, base allowance), and view the dated **Bank history** of earnings, purchases and deposits. **Start a fresh week** resets only the weekly task dots; every kid's credit stays.
4. **Settings.** An optional automatic base allowance deposit, and the Lock Screen privacy toggle (show or hide dollar amounts, see §7).

### `prototypes/01-passbook-ledger.html`: "The Allowance Book"

- **Layout:** landscape split view. On the left, a sunny illustrated passbook for each kid: a coral or sky cloth-cover header with the avatar, then an open page of the week's entries as rows on white, each with its domain icon chip. On the right, a detail page for adding an entry or reviewing one.
- **Money:** one credit balance in `type.money-xl`. Bank history is behind `See more` and in Parent view.
- **Tasks:** rows show an icon, `Dishes` and `● ● ● ○ ○`. Prices show only in Parent view. When a task is full, its chip turns to `state.full` with a filled ring and `All done`.
- **Extra credit:** a mint "Extra pages" tab at the back of the book. Finished books get a small cover sketch and a title.
- **Music stance: practice is paid work.** The kid page shows a `Music` row with dots. In Parent view, each day's practice is a ledger entry ("Piano · 20 min · 40¢") with a weekly cap.
- **Question it tests:** does paying for practice make kids feel proud and motivated, or does it make practice feel transactional?
- **Lock Screen preview:** rectangular widget "G $6.50 · L $5.00" (amounts shown when the parent allows it), plus an inline widget for the waiting count.

### `prototypes/02-week-board.html`: "The Fridge Board"

- **Layout:** a landscape Mon–Sun grid, like a cheerful fridge chart. There is one row band per kid in their wash color with an Outfit name on the left. Days are columns. Task icons sit like round magnets in the cells, tap to add. Today's column gets a soft sunshine wash.
- **Tasks:** a tray along the bottom holds task magnets with their remaining weekly count shown as dots. When a magnet runs out, it shows "Full for this week" and fades to `state.full`.
- **Extra credit:** a separate small mint corner labeled `Extras`. It is empty white when nothing is logged.
- **Music stance: a separate unpaid practice row.** Under each kid's band is a lilac row with one dot per day: filled for played, open for not yet. Minutes show only in Parent view. It never turns into money.
- **Question it tests:** does keeping practice visible but unpaid, next to paid chores, read clearly to a 5-year-old and a 7-year-old?
- **Lock Screen preview:** two circular widgets, one practice ring per kid with initials, plus a rectangular widget "Today: G ✓ piano · L 10 of 20 min".

### `prototypes/03-goal-shelf.html`: "The Goal Shelf"

- **Layout:** portrait iPad. Bank credit and tangible goals sit front and center on crisp white. A Gaia / Luca switcher sits at the top, followed by the kid's active **Goal** hero (e.g., Gaia's `$18.50` credit toward a `$25.00` watercolor set; Luca's `$14.00` toward a `$30.00` LEGO Space Rover) shown as a picture of the goal and a smooth progress bar filled by their credit. When a kid is ready, a parent buys it and deducts it in Parent view → Bank. Below sit capped tasks (a sunshine icon, a 1–2 word label, countable dots and `All done`), a quiet mint `Extras` shelf (`Read a book`, `Feast Academy`, `Other`, with no empty slots) and a lightweight lilac `Music` check-in.
- **Music stance: unpaid craft, marked "Heard" — without becoming a practice app.** No stopwatch, no metronome, no piece switcher (that belongs in Kata). A kid simply taps `Music` to check off today, with nothing to type. Minutes and notes are optional and are logged in Parent view; in Parent view a grown-up taps **Heard** and can add a warm one-line response. Blank days are just calm open dots.
- **Parent view:** 4 tabs — **Review** (approve tasks/extra credit, mark music Heard), **Tasks & goals** (add/edit/remove tasks, set prices & weekly caps, and edit/add each kid's goal target), **Bank** (deduct purchases, optionally add credit, Bank history, start a fresh week), and **Settings** (Lock Screen amounts toggle).
- **Question it tests:** does tying bank credit directly to a concrete goal (while keeping music practice a lightweight daily check-in) feel more motivating and natural than a ledger or week grid?
- **Lock Screen preview:** portrait monochrome iPadOS widgets — two circular goal/practice rings for `G` and `L`, plus rectangular widgets showing today's practice status, goal progress, and waiting count.

### `prototypes/04-kitchen-counter.html`: "The Kitchen Counter"

- **Layout:** landscape, always on, a Guided Access station. Two tall columns: Gaia on the left on a coral wash header, Luca on the right on a sky wash header. Each column has a `type.hero` name, then 3–5 huge soft task buttons (72px tall or more, each with an icon, a 1–2 word label and countable dots), then a daily `Music` checkpoint, then one big credit balance at the bottom. Purchases and Bank history are in Parent view.
- **Extra credit:** a quiet `Extras` button per kid. Tapping it opens a bottom sheet with three big choices (`Read a book` · `Feast Academy` · `Other`). The button has no count and no badge when nothing has been logged.
- **Music stance: an unpaid daily checkpoint.** One round lilac `Music` button. It presses smoothly into a check and then shows a small clock, meaning it's waiting for a grown-up, until a parent confirms it. It resets each morning with no history of guilt.
- **Parent access:** a small lock icon in the corner opens the Parent view (§9.1) after Face ID or a passcode.
- **Cozy Evening:** switches on automatically after a parent-chosen time and dims the station for the evening.
- **Question it tests:** can both kids use a shared station side by side, at a glance, with no reading required?
- **Lock Screen preview:** a rectangular widget "Gaia ✓ · Luca — · 3 waiting", an inline widget, and a note in the preview that this station mostly lives in Guided Access rather than on the Lock Screen.

**How the four will be compared:** run with the kids, not only the parents.

- Can Gaia and Luca each find their own column and log a task without help?
- Can Luca (5) count the dots to see what's left, and does Gaia (7) understand `All done`?
- Does extra credit feel like a bonus rather than homework?
- Which practice stance do the kids and parents prefer after one real week?