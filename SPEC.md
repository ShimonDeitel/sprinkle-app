# Sprinkle — Tooth Fairy Tracker

Category: Parenting / Family · Platform: iOS 17+ · Bundle: `com.shimondeitel.sprinkle`

## Concept

A parents'-own-device app for logging every lost baby tooth: which kid, which
tooth, when, an optional photo of the tooth or gap, and what the tooth fairy
left. Sprinkle suggests a reasonable amount when you log a tooth, schedules a
local reminder that evening so the tooth-fairy visit doesn't get forgotten,
and — for families with more than one kid, or who want the full history —
shows a "smile map" timeline of every tooth lost over the years, with a
running payout total per kid.

Fully offline. No AI, no network calls, no CloudKit/iCloud sync. Everything —
kid profiles, the tooth log, photos — lives in SwiftData and the Documents
directory on the device it was entered on.

## Problem / evidence

Parents lose track of this constantly: which tooth was it, how much did we
leave last time, did we already do the reminder tonight. It's a recurring,
mildly stressful bit of household admin (usually remembered at 11pm) with no
dedicated place to log it — it ends up scattered across text messages,
calendar notes, or nothing at all, and the "keepsake" aspect (a simple
per-kid timeline of a childhood milestone) is lost entirely once the info
isn't written down anywhere.

## Free tier

- One kid profile.
- Full tooth log for that kid: date, tooth (via a simple two-row mouth
  diagram), optional photo, amount, optional note.
- The going-rate benchmark suggestion when logging a tooth.
- The evening reminder notification.
- The fairy-reveal animation after every log.

## Pro — $2.99/month (auto-renewable subscription, `com.shimondeitel.sprinkle.pro.monthly`)

- Multiple kid profiles (no limit).
- The smile-map timeline view: every tooth a kid has lost, in chronological
  order, drawn as a connected timeline.
- Per-kid payout history and running total.

## Going-rate benchmark — how the numbers were chosen

There is no live "tooth fairy rate" data feed — nothing like that exists —
so this is a static, build-time benchmark reasoned about like this:

- Delta Dental has run an annual "Original Tooth Fairy Poll" for years and
  the widely reported national-average range for what's left per tooth has
  hovered in the neighborhood of $4–$6 in recent years (it moves a little
  year to year with inflation, and varies a lot by region — it is a mean
  across a very wide distribution, not a fixed rate). Sprinkle doesn't try
  to track that survey live; it bakes in a single reasonable point estimate
  in that range and says so plainly in the app and here, rather than
  presenting it as precise or current.
- **$5.00** is used as the baseline for an ordinary incisor or canine.
- **$5.50** for a molar — anecdotally (and in a lot of informal parent
  polling/forum discussion) molars are treated as a slightly bigger
  milestone than a front tooth, and some families intentionally pay a bit
  more for them; this is a soft convention, not a hard rule, which is why
  the bump is small.
- **$6.00** for a first tooth (a kid's very first logged tooth), reflecting
  the common practice of the first lost tooth being treated as a bigger
  occasion and paid a bit more than subsequent ones.

The suggestion is always editable — Sprinkle proposes a number, the parent
can change it before saving, and nothing is ever silently overwritten.

## Signature animation hook

**Fairy reveal**, shown after every tooth is logged (and revisitable any
time from that log entry): a small vector fairy — two wing shapes and a
glowing body, no photography, no emoji — flies in an arc across a night-sky
gradient, leaving a trail of fading four-point sparkle glyphs behind it
(`SparkleShape`, staggered opacity per trailing frame). The tooth (drawn as
a vector molar silhouette) then does a 3D flip (`rotation3DEffect` on the
Y-axis) and reveals a gold coin on the other side, with the logged amount
and tooth name fading in underneath. It's meant to be shown to the kid the
next morning as the "reveal," or just enjoyed by the parent in the moment —
either way it's a real animated payoff, not a static confirmation screen.

## Design

Moonlit-nursery palette: a deep indigo night sky (`#171233` → `#2B1F5C`)
for the reveal screen, soft lavender/periwinkle (`#8C7BE6`) as the primary
UI tint against an off-white/near-black "moonlight" background depending on
appearance, and one warm gold accent (`#F2B94C`) reserved strictly for
money — the going-rate figure, payout totals, and the coin itself — so it
always reads as "this number is currency" at a glance. Rounded, soft-glow
panels (not the sharp drafting-table look used elsewhere in this app
lineup) fit a bedtime/keepsake app rather than a utility. All iconography —
the tooth, the coin, the sparkles, the fairy — is drawn as SwiftUI vector
`Shape`s; there are no emoji and no bitmap icon assets anywhere in the UI.

## Data model (SwiftData, on-device only)

- `Kid`: id, name, colorIndex (avatar tint), createdAt.
- `ToothRecord`: id, kidID, tooth (one of 20 `ToothSlot` cases — the primary
  dentition, named in plain English, not FDI/Universal notation), dateLost,
  amount, note, optional photo filename (photo bytes live in
  `Documents/ToothPhotos/`, referenced by filename only), createdAt.

## Reminder

`NotificationService` schedules a single local `UNNotificationRequest` for
the evening a tooth is logged (default 8pm local time; if 8pm has already
passed it fires an hour after the current time instead, so it's never
scheduled in the past) via `UNCalendarNotificationTrigger`. Purely local —
no push infrastructure, no server.

## Tests

`SprinkleTests/SprinkleLogicTests.swift` covers, with hand-verified plain
values and no network or persistence:

- `PayoutCalculator.benchmarkAmount` — first-tooth bonus, molar vs.
  incisor/canine pricing.
- `PayoutCalculator.total` — sums correctly, including a floating-point
  rounding case (`0.1 + 0.2` must display as a clean `0.30`).
- `PayoutCalculator.timelineOrdered` — oldest-lost-tooth-first ordering,
  and that it filters to only the requested kid.
- `PayoutCalculator.historyOrdered` — most-recently-logged-first ordering.
- `ToothSlot` — arch/kind classification and that all 20 primary teeth are
  represented exactly once.
- `NotificationService.fireDate` — pure date math for the evening-reminder
  scheduling, both the same-day and already-passed-today branches.
