# Allowance Design

Allowance is a household app for a shared family iPad. Three things come first:

- a weekly allowance,
- weekly task limits,
- a daily music practice log.

Kids and parents both use it. It sits on the kitchen counter, and people read it from across the room or from the Lock Screen without unlocking. It carries the sibling repositories forward: warm materials and cold geometry from Loopflow, the music stand legibility of Kata, the single focal point of Etude, the quiet library of Manabot Academy, and the household voice of Hootro.

This document is permanent. When a screen and this document disagree, fix the screen or change this document on purpose. Don't let them drift apart.

---

## 1. Framing and purpose

**What it is now.** One iPad, one household, one to four kids. Each kid has:

- a weekly allowance, shown as a ledger,
- a set of tasks, each with a weekly cap,
- a daily practice log for their instrument,
- optional extra credit: self-directed work that isn't a chore, like reading a book or a Feast Academy lesson.

Parents set the rules, review completed work, and approve payouts. Kids record what they did and can see exactly where they stand.

Extra credit carries no obligation. Unlike a capped task, it shows no empty slots, so nothing reads as owed. A kid records what they did (a book title, a Feast Academy lesson) and a parent approves it. It can be uncapped or have a loose cap.

**What it becomes.** A household hub served from a small internal server on the home network: schedules, routines, meal plans, shared lists. Growth is additive. Each new module gets a place in the navigation. It never gets a spot on the first screen unless it earns it through daily use.

**What it is not.** It is not a game, a behaviour-modification engine, a surveillance tool, or a cloud service. The household is one trust boundary. Data lives on the household server and the iPad. Rules are plain text anyone in the family can read.

**The sacred constraint.** The family's flow is sacred. Every interaction either sustains it or breaks it. A kid should be able to log a task in two taps and walk away. A parent should be able to review the week in under a minute.

---

## 2. Core principles

1. **Respect the kids.** Kids are members of the household doing real work for real money. The app treats their tasks, earnings, and practice with the same dignity as an adult's bank statement. It doesn't use cartoon rewards, guilt, or manipulation.

2. **Legible from the kitchen counter.** The primary state of every kid must be readable at 2–3 m: name, this week's balance, and today's practice status. If it can't be read from the sink, it's too small, too light, or too crowded.

3. **Quiet materials, clear stakes.** The surface is warm paper and ink. Color, weight, and motion go only to what needs a decision: a cap about to be reached, work waiting for a parent, a payout due. A healthy week looks calm.

4. **Weekly limits are visible geometry.** A cap is a row of slots, not a number hidden in settings. "Dishes, 3 of 5 this week" appears as five cells with three filled. Kids learn the rule by seeing its shape. Extra credit deliberately has no empty slots, so optional work never looks like unfinished obligation.

5. **Music practice is a craft.** Practice is logged like a musician's notebook: piece, minutes, one honest note. Each prototype below takes a deliberate stance on whether practice pays money. None of them treats practice as a streak to protect.

6. **Glanceable from the Lock Screen.** The most-asked household question ("How much do I have? Did I practice?") is answered without unlocking. Lock Screen content is designed for monochrome tinting, so it never relies on hue.

7. **One household, room to grow.** Local-first, self-hosted, inspectable. New household modules inherit these tokens and laws without exception. Growth never adds chrome to the first screen.

---

## 3. Permitted vocabulary

Anything outside this block is a lint failure. Tests parse the fenced block below.

```permitted
# Typography
font.display        = "Old Standard TT"            # upright only; weights 400, 700
font.ui             = "Atkinson Hyperlegible Next" # weights 400, 500, 700
font.mono           = "Spline Sans Mono"           # machine bytes only: IDs, hashes, server logs
font.italic.display = forbidden
font.numeric        = tabular-nums                 # required on all money, counts, timers, dates

# Type scale (pt, iPad; Dynamic Type scales from these)
type.lockscreen     = system-widget                # WidgetKit renders with system font; see §7
type.caption        = 15
type.body           = 17
type.label          = 19
type.title          = 24
type.kid-name       = 34                           # display
type.balance        = 44                           # ui, 700, tabular
type.stage          = 64                           # practice timer, single focal readout
type.minimum.kitchen= 19                           # smallest text meant to be read at distance
line-height.body    = 1.4
line-height.display = 1.15

# Spacing (pt, 4-pt grid)
space = 4, 8, 12, 16, 24, 32, 48, 64
space.heading.above >= 2 * space.heading.below

# Radii
radius.none  = 0
radius.tight = 4     # controls, slots, fields
radius.sheet = 8     # stage sheets, floats
radius.max   = 8     # no pills, no Capsule()

# Lines and elevation
border.hairline = 1px color.border
border.strong   = 1px color.borderStrong      # floats only
shadow.float    = 0 2px 8px rgba(35,27,22,0.12) # floats only; never on flat panels
blur            = forbidden on reading surfaces

# Touch targets
target.min          = 44x44
target.kid.primary  = 52x52
target.gap.min      = 8

# Motion
motion.color    = 100ms ease-out
motion.move     = 180ms ease-out
motion.sheet    = 240ms ease-out
motion.spring   = forbidden (bounce, elastic, overshoot)
motion.reduced  = travel 0ms; color changes retained

# Colour tokens (values in §4)
color.desk, color.stage, color.surfaceMuted, color.border, color.borderStrong,
color.ink, color.inkSecondary, color.accent, color.onAccent,
color.done, color.waiting, color.waitingFill, color.problem,
color.pencilRed, color.pencilBlue, color.inTune,
kid.pine, kid.sienna, kid.prussian, kid.plum

# Accent budget
accent.primary.per-scope = 1
```

---

## 4. Materials, colour and kid identity

### Surface roles

| Role | Use |
|---|---|
| `desk` | The ground behind everything. It recedes. |
| `stage` | The focused sheet: one kid's week, the practice stand. |
| `surfaceMuted` | Wells: empty slots, input fields, inactive weeks. |
| Float | Popovers and confirmations only. Opaque, with `borderStrong` and `shadow.float`. |

There is one framed level per scope. Content inside the stage is grouped by whitespace and at most one structural hairline.

### Day (Spruce Paper)

| Token | Hex | Contrast | Use |
|---|---|---|---|
| `desk` | `#F7F2EA` | — | Ground |
| `stage` | `#FFFCF6` | — | Focused sheet |
| `surfaceMuted` | `#EEE6DA` | — | Wells, empty slots |
| `border` | `#DCD1C1` | non-text | Hairlines |
| `borderStrong` | `#B9AC99` | non-text | Float edges, slot outlines |
| `ink` | `#231B16` | 15.9:1 on desk | Primary text |
| `inkSecondary` | `#6B5F54` | 5.6:1 on desk, 5.0:1 on muted | Secondary text |
| `accent` | `#722F37` | 9.6:1 on desk | The one primary action |
| `onAccent` | `#FFFCF6` | 10.2:1 on accent | Text on accent |
| `done` | `#2D6A4F` | 5.7:1 on desk | Approved, paid |
| `waiting` | `#7A5F24` | 5.4:1 on desk | Waiting for parent check (text, glyph) |
| `waitingFill` | `#B0812A` | non-text only | Slot fill for pending work |
| `problem` | `#A64038` | 5.5:1 on desk | Cap reached, conflict, failed sync |
| `pencilRed` | `#C23B32` | 4.6:1 on stage | Parent annotation on practice notes |
| `pencilBlue` | `#2F5DA8` | 6.2:1 on desk | Kid annotation on practice notes |
| `inTune` | `#2F7469` | 5.6:1 on desk | Practice goal met |

### Evening (Warm Walnut)

| Token | Hex | Contrast | Use |
|---|---|---|---|
| `desk` | `#1D1814` | — | Ground |
| `stage` | `#29221C` | — | Focused sheet |
| `surfaceMuted` | `#342B24` | — | Wells |
| `border` | `#463B32` | non-text | Hairlines |
| `borderStrong` | `#65574A` | non-text | Float edges |
| `ink` | `#F2EADF` | 15.0:1 on desk | Primary text |
| `inkSecondary` | `#B8AC9C` | 7.1:1 on stage | Secondary text |
| `accent` | `#D98A93` | 6.1:1 on stage | Primary action |
| `onAccent` | `#1D1814` | 6.9:1 on accent | Text on accent |
| `done` | `#8CC4A8` | 7.5:1 on stage | Approved, paid |
| `waiting` | `#D9B36A` | 8.0:1 on stage | Waiting for parent check |
| `waitingFill` | `#9A7428` | non-text only | Pending slot fill |
| `problem` | `#E58A7F` | 6.3:1 on stage | Cap reached, conflict |

Contrast ratios use WCAG relative luminance. Any new token needs its computed ratio in this table before it merges.

### Semantic tones

Every semantic state has three carriers, and hue is always only one of them.

| State | Glyph | Word | Tone |
|---|---|---|---|
| Done and approved | Filled slot with check | "Approved" | `done` |
| Waiting for parent | Half-filled slot | "Waiting for a parent" | `waiting` / `waitingFill` |
| Cap reached | All slots filled, closing rule | "Full for this week" | `ink`; `problem` only if someone tries to go over |
| Problem | Outlined slot with cross | Names the problem | `problem` |
| Idle or healthy | Nothing | Nothing | None |

A full cap is not a failure. It shows in `ink` with its geometry closed. `problem` is reserved for an attempt that went over the limit.

### Kid identity pigments

There are four archival pigments, taken from Etude and adjusted for contrast. Each kid gets one at setup.

| Token | Day | On Day desk | Evening | On Evening stage |
|---|---|---|---|---|
| `kid.pine` | `#1B4332` | 10.0:1 | `#7FB89A` | 7.0:1 |
| `kid.sienna` | `#9A4A20` | 5.6:1 | `#E0996B` | 6.8:1 |
| `kid.prussian` | `#245A8A` | 6.7:1 | `#8DB4E0` | 7.4:1 |
| `kid.plum` | `#7A4576` | 6.6:1 | `#CFA0CB` | 7.2:1 |

Rules for identity pigments:

- **Identity is carried by name first.** The pigment sets the kid's name in `Old Standard TT` and draws one 1px hairline under their column header. It never fills a whole surface.
- **No stripes.** The pigment never appears as a leading-edge bar, a dot, or a badge.
- **No collision with status.** Pigment and status never share a surface. `kid.pine` and `done` are close in hue, and the separation is structural: a pigment appears only on the name and header rule, and a status tone appears only on slots and state words.
- **Lock Screen.** WidgetKit tints Lock Screen widgets into monochrome vibrancy, so pigments disappear there. On the Lock Screen a kid is identified by their name or initial, never by color.

---

## 5. Typography, hierarchy and legibility at a distance

### Families by content type

- **`Old Standard TT`, upright:** kid names, the household name, ledger titles ("Week of 14 December"), piece names ("Minuet in G"). Never italic, never body text, never below 24 pt.
- **`Atkinson Hyperlegible Next`:** everything else. Task labels, buttons, states, money, counts, timers, dates. It is built for distinguishing letterforms, which helps early readers (I/l/1 and 0/O are distinct). Always `tabular-nums` for numbers.
- **`Spline Sans Mono`:** server IDs, sync hashes, and diagnostic logs on the parent settings screen. Never a label, a count, or a balance.

### Hierarchy

Each screen has one focal point. Spend scale, whitespace, and position before color.

| Screen | Focal point |
|---|---|
| Household overview | Each kid's balance (`type.balance`, 44 pt, 700) |
| Kid week | That kid's slots for the week |
| Practice stand | The timer (`type.stage`, 64 pt) |
| Parent review | The count of items waiting, then the list |

Layout rules:

- Headings have at least twice as much space above as below.
- Use balanced wraps for titles and pretty wraps for notes.
- No orphaned single words on kid-facing labels.

### Kitchen-distance minimums

| Content | Min size | Weight | Readable at |
|---|---|---|---|
| Balance | 44 pt | 700 | 3 m |
| Kid name | 34 pt | 400 display | 3 m |
| Practice timer | 64 pt | 500 | 4 m |
| Task label (kid-facing) | 19 pt | 500 | 1.5 m |
| Secondary or meta text | 15 pt | 400 | Arm's length only |

Nothing meant for distance reading goes below 19 pt. Secondary text at 15 pt is acceptable only on parent screens and notes. Dynamic Type scales up from these sizes, never down. Layouts reflow at the largest accessibility size without truncating money or names.

### Numbers

- Money is always written in full with its currency: "$4.50", never "4.5".
- Counts read as "3 of 5", not "3/5", on kid-facing screens.
- Timers read as "12:04" in tabular figures, so the digits don't shift.

---

## 6. Voice and kid-respectful copy

The voice is warm, direct, competent, and honest. It talks to kids the way a good music teacher or a fair older sibling does. It doesn't sound like a children's-show host, it doesn't fake enthusiasm, and it doesn't use guilt.

Copy rules:

- Use sentence case.
- Lead actions with verbs.
- Name the item affected.
- Say what is uncertain.
- Offer a real way forward.

| Situation | Say this | Not this |
|---|---|---|
| Logging a task | "Log dishes" | "Complete quest!" |
| Task logged | "Dishes logged. Waiting for a parent." | "AWESOME JOB!! 🎉" |
| Cap reached | "Dishes is full for this week. It opens again Monday." | "Whoa, slow down, superstar!" |
| Trying past the cap | "Dishes is full this week. Ask a parent if this one should count." | "Limit exceeded." |
| Parent approves | "Approved by Dad. $1.00 added." | "Ka-ching! 💰" |
| Logging extra credit | "Log extra credit" | "Earn bonus points!" |
| Extra credit logged | "Feast Academy lesson logged. Waiting for a parent." | "Overachiever alert! 🌟" |
| Extra credit approved | "Finished Charlotte's Web. Approved by Mom, $1.00 added." | "Bookworm bonus unlocked!" |
| Parent declines | "Not approved. Mom's note: the counter still needs wiping." | "Rejected." |
| Balance | "$12.50 this week" | "You're rich!" |
| Payout | "Pay Ada $12.50 for the week of 14 December" | "Cash out!" |
| Practice started | "Practicing Minuet in G" | "Let's rock! 🎸" |
| Practice logged | "22 minutes on Minuet in G. Goal was 20." | "Streak: 14 days! Don't break it!" |
| No practice yet | "No practice logged today." | "You're losing your streak 😢" |
| Missed day | "Tuesday: no practice." | "You broke your streak." |
| Practice note prompt | "What went well? What needs work?" | "How awesome was practice?" |
| Sync uncertain | "Not synced since 8:14 pm. Changes are saved on this iPad." | "Oops! Something went wrong." |
| Parent review queue | "4 items waiting for a parent" | "🔔 4 new!" |
| Empty week | "Nothing logged yet this week." | "Get started on your adventure!" |

---

## 7. iPad Lock Screen architecture and reality check

### Principles

1. **Answer the two questions.** The Lock Screen answers "How much do I have this week?" and "Did I practice today?" for each kid. Nothing else goes there.
2. **Read-only by default.** Nothing that changes money happens without unlocking. Logging and approval stay in the app.
3. **Monochrome-first.** Design every Lock Screen surface as if it will render as a single tint, because it will.
4. **Privacy matches the room.** The iPad is in a shared room. Only show data the household has agreed is fine for any visitor to see. Balances can be hidden per household in settings.

### What iPadOS actually supports

| Capability | Reality |
|---|---|
| **Lock Screen widgets (iPadOS 17+)** | WidgetKit `accessoryCircular`, `accessoryRectangular`, and `accessoryInline` families. In landscape they sit in a left-hand column beside the clock; in portrait they sit in a row below the clock. Inline sits above the clock. |
| **Rendering** | Widgets render in vibrant or tinted monochrome. Custom colors, pigments, and fonts are largely overridden. Old Standard TT won't render reliably there, so don't depend on it. |
| **Refresh budget** | Widgets update on a timeline plus a system-managed reload budget (roughly dozens per day, not real time). The app requests a reload via `WidgetCenter` after each change while it's running. Staleness has to be acceptable and visible ("as of 6:40 pm"). |
| **Data access while locked** | Widget data lives in an App Group container with `NSFileProtectionCompleteUntilFirstUserAuthentication`. Complete protection would make the widget blank after the device locks. |
| **Interactive widgets (iOS/iPadOS 17+)** | App Intent buttons exist. On the Lock Screen many intents require authentication, and money-changing actions must. Don't design Lock Screen taps that mutate state. |
| **Live Activities (iPadOS 17+)** | ActivityKit Live Activities appear on the iPad Lock Screen (there's no Dynamic Island). They suit a running practice timer or "practice in progress". A Live Activity stays active for up to about 8 hours and lingers up to 4 more after it ends. Updates come from the running app or from ActivityKit push through APNs. |
| **APNs and the home server** | Remote pushes require APNs, which is an outbound dependency on Apple. A local-only server can't push to the Lock Screen without it. The baseline therefore updates from the app itself. APNs is an opt-in for households that accept it. |
| **StandBy** | StandBy is iPhone-only. It doesn't exist on iPad. Don't design for it. |
| **Kitchen dock mode** | Guided Access (Settings → Accessibility) locks the iPad to Allowance with a passcode, optionally with a time limit. Pair it with Auto-Lock set to "Never" while docked. This is the "always visible" mode; the Lock Screen is the "glance when asleep" mode. |
| **Shared iPad** | Apple's Shared iPad feature (multiple users) is for managed education and business devices, not consumer households. The household model is one device account with in-app family profiles, and parent actions are gated by a parent passcode or Face ID. |

### What goes on the Lock Screen

| Family | Content |
|---|---|
| `accessoryRectangular` (one per kid, up to four) | Line 1: name. Line 2: "$12.50 · practiced 22 min". Line 3: "Dishes full · 2 waiting". |
| `accessoryCircular` | Kid initial plus a ring showing today's practice minutes against goal. The ring shape carries the meaning, not its color. |
| `accessoryInline` | A household summary, e.g. "3 of 4 practiced · 5 waiting for a parent". |
| Live Activity | A running practice session: kid name, piece name, elapsed time (the system timer style), and minutes against goal. It ends when the session is logged. |

Never on the Lock Screen: parent notes, declined-item reasons, history, or anything that invites comparing siblings by rank.

---

## 8. Anti-slop law: what never ships

### Inherited from Loopflow, Kata, Etude and Manabot

- No leading-edge accent stripes (`border-left` ≥ 2px) on rows, cards, callouts, or items. Selection is a tonal fill with crisp ink.
- No eyebrow pills, all-caps tracked kickers, sticker badges, or `Capsule()` in chrome.
- No cards nested in cards. No border around every block.
- No decorative status dots, pulsing dots, emoji bullets, or clip-art icons.
- No frosted glass over reading surfaces, purple gradients, neon glows, or decorative gradients of any kind.
- No bounce, elastic, or spring-overshoot motion. No scroll-reveal.
- No text below 4.5:1 contrast. No meaning carried by hue alone.
- No more than one primary accent action per active scope.
- No truncated money, names, or state words.
- No italic display type.
- No mono type for UI labels or counts.
- No giant standalone KPI cards. Show progression: slots, weeks, ledgers.

### Specific to a kids' app

- No confetti, fireworks, coins raining, or celebration overlays.
- No streak counters, streak-loss warnings, or "don't break the chain" copy.
- No XP, levels, points separate from real money, or virtual currency.
- No mascots, cartoon characters, or talking animals.
- No sibling leaderboards, rankings, or "Ada earned more than Theo" comparisons.
- No loot boxes, random rewards, or variable-ratio reinforcement.
- No push notifications that guilt, nag, or use a countdown to create urgency.
- No sound effects on task completion. Only the practice metronome makes sound.
- No parent surveillance framing ("Monitor your child"). Parents review work; they don't watch kids.
- No exclamation marks in system copy.
- No dark patterns for parents either: no upsells, no accounts, no cloud lock-in.

---

## 9. Prototype exploration plan

Four self-contained HTML prototypes, each a single file using the tokens in §3. Each one explores a distinct spatial model and a distinct stance on paying for practice. All four obey this document without exception.

### `prototypes/01-passbook-ledger.html`: "The passbook"

- **Metaphor.** A savings passbook. Each kid has a bound ledger, and every approved task is an entry with date, item, and amount, with a running balance in the right column.
- **iPad layout.** Landscape split view. The left column lists the kids' names in display type, each with the week's balance. The right stage is the selected kid's ledger page for the week. Pending entries are in `waiting`, approved ones in `ink`. Task caps sit above the ledger as a compact slot strip per task.
- **Limits and rewards.** Each task has a price and a weekly cap. An entry becomes money only when a parent approves it. At the end of the week the page is ruled off, and the parent pays out in one action. Savings carry forward as the opening line of the next page. Extra credit is an optional strip below the capped tasks; each approved item enters the ledger with a short title or lesson note.
- **Music practice stance.** *Practice is paid work.* Practice is a ledger line like any other task: "Practice, 20 min: $0.50", capped at once per day. Honest and simple, but it tests whether paying for practice cheapens it.
- **Lock Screen.** One rectangular widget per kid: name, week balance, count of entries waiting. The inline widget shows the total waiting for a parent.

### `prototypes/02-week-board.html`: "The week board"

- **Metaphor.** A household planning board on the fridge, as a grid: kids in rows, days of the week in columns.
- **iPad layout.** A full-width landscape grid, readable from across the kitchen. Each cell holds that kid's slots for that day. Tapping a kid's name opens a stage sheet with their tasks, caps, and balance. Today's column is a tonal fill, not a stripe.
- **Limits and rewards.** Caps are drawn as slot rows that span the week. A task with a cap of 5 shows five cells distributed across the days as they're used. The allowance is a fixed weekly base plus per-task pay, and the balance sits at the end of each row. Extra credit is logged from the kid's sheet and shows as a quiet plus mark on the day, with no empty slots.
- **Music practice stance.** *Practice is not paid.* It gets its own row beneath each kid, separate from chores, and shows minutes per day against the teacher's goal. It never feeds the balance. This tests whether a visible, unpaid record is enough motivation on its own.
- **Lock Screen.** A rectangular widget per kid showing seven small day cells for practice (filled, partial, or empty, with the shape carrying the meaning) and the balance as text. The circular widget shows today's practice ring.

### `prototypes/03-practice-room.html`: "The practice room"

- **Metaphor.** A music stand. The app opens to the practice stand for whoever is up next. Chores and money are one tab away.
- **iPad layout.** Portrait, made for a piano or music stand. The focal point is the 64 pt timer with the piece name in display type above it. Below are a metronome, a notes field with pencil tones (kid in `pencilBlue`, parent in `pencilRed`), and a log of the last seven sessions. The allowance ledger is a secondary tab.
- **Limits and rewards.** Chores are identical to prototype 01 but secondary in layout. Tasks with reached caps collapse to a single "Full this week" line. Extra credit is a secondary section inside the Allowance tab, with notes in the same blue and red pencil tones.
- **Music practice stance.** *Practice is a craft, heard and acknowledged.* Practice earns no money. Instead a parent marks a session "Heard" and can leave one written line. The reward is attention and a written record. The weekly view reads like a teacher's notebook: pieces, minutes, notes.
- **Lock Screen.** A Live Activity while practicing (kid, piece, elapsed time, goal). When idle, a rectangular widget: "Ada: Minuet in G, 22 min today, heard". The circular widget shows a minutes ring and initial for each kid.

### `prototypes/04-kitchen-counter.html`: "The kitchen counter"

- **Metaphor.** An always-on household station for Guided Access dock mode. It's built to be glanced at while walking past, and logging is fast.
- **iPad layout.** Landscape with one column per kid (up to four), each headed by the name in its pigment with a 1px rule underneath. Each column shows, top to bottom: balance at 44 pt, today's practice status as words, and at most three task buttons at 52 pt. A parent corner, gated by passcode or Face ID, opens review as a float. Evening palette switches on at sunset.
- **Limits and rewards.** Money is split at payout into three accounts set by the parents: Spend, Save, and Give. They are shown as three tabular figures, not as jar illustrations. Caps show as "2 of 3" beside each task button. When a cap fills, the button is replaced by the words "Full this week", not greyed out. Extra credit is a quiet trigger beside More tasks, so the 3 m view stays calm; approved items feed Spend, Save, and Give.
- **Music practice stance.** *Practice is a household checkpoint.* It's a daily yes or no with minutes, and it gates nothing and pays nothing. Once practice is logged each day, the parent's weekly payout confirmation shows "Practiced 6 of 7 days" beside the amount. It's visible and fair, with no bonus attached.
- **Lock Screen.** Built for when the iPad sleeps out of dock mode. The inline widget reads "3 of 4 practiced · 5 waiting". Rectangular widgets per kid show the Spend balance and practice status. The circular widget shows the count of items waiting for a parent.

### Evaluation across the four

Each prototype will be judged on:

- time to log a task (target: 2 taps, under 5 s),
- time for a parent to review the week (target: under 60 s),
- whether kitchen-distance reading works at 3 m,
- whether Lock Screen content stays legible in monochrome,
- which practice stance the family actually keeps using after two weeks.
