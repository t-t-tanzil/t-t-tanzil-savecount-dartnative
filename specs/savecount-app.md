# Spec: Savecount demo (DartNative + Flutter baseline)

Savecount tracks subscriptions and free trials so you don't pay for what you forgot. This demo is **local-only**: no account, no sync, no household sharing, no paywall.

If Taqi gave a path to the real Savecount Flutter source, open it read-only and match its screen layout, wording, colors and icons where they fit this spec. Where the real app and this spec differ, this spec wins (it removes everything cloud- or payment-related). Write the differences you chose in `NOTES/decisions.md`.

## Shared core: `packages/savecount_core` (pure Dart)

- `Subscription { id, name, price (int minor units), currency (ISO 4217), cycle (weekly|monthly|quarterly|yearly), anchorDate (first billing date), isTrial, trialEndDate?, category, remindDaysBefore (0|1|3|7), notes?, canceled (bool), createdAt }`
- `nextRenewal(sub, today)`: the next billing date on or after today. Month-end rule: anchor on the 31st bills on the last day of shorter months. Trials: the next charge is `trialEndDate`.
- `upcoming(subs, from, days)`: (date, sub) pairs in range, sorted.
- `monthlyCost(sub)` / `totals(subs, currency)`: weekly ×52/12, quarterly /3, yearly /12. Integer math in minor units, round half-even only at display.
- `formatMoney(minor, currency)` without `intl` if possible. If `intl` is needed, use `dartnative_intl` on the DN side and say so in decisions.
- `SeedData.demo()`: 12 realistic subs (Netflix, Spotify, iCloud+, ChatGPT, Adobe, gym, a 7-day trial ending in 2 days, one yearly domain, one canceled). `SeedData.stress(n)`: n deterministic subs (fixed seed) for the scroll benchmark.
- `SubscriptionRepository` interface: `all()`, `get(id)`, `upsert(sub)`, `delete(id)`, `clear()`, `watch()` (Stream). Each app supplies its own implementation.
- 100% unit-tested: renewal math (month-end, leap year, Feb 29 anchor, trial, DST-irrelevant because dates are date-only), totals, upcoming.

## Storage

- DartNative app: `dartnative_sqlite` (check the current version in `ref/dartnative/plugins/dartnative_sqlite/README.md`).
- Flutter app: `sqflite`.
- Same schema, one table `subscriptions`, same indexes. Schema version 1.

## Screens (both apps identical)

Bottom tab bar with 3 tabs. Use the real native tab bar on DN (`BottomNavigationBar`; check `docs/widgets.md`).

### 1. Subscriptions (tab 1, home)
- Header card: "This month" total and "Per year" total in the default currency. Subs in other currencies are listed separately, never converted (no FX in a demo).
- List sorted by next renewal. Row: name, category icon, price + cycle ("€12.99 / mo"), "in 3 days" / "today" / "tomorrow", TRIAL badge (orange) if trial, strikethrough + grey if canceled (sorted last).
- Tap → Detail. Swipe-to-delete with undo (if DN supports `Dismissible`, check `widgets.md`; otherwise long-press → native alert `showAlert` with Delete).
- "+" in the app bar → Add.
- Empty state: an illustration-free message + "Add your first subscription" + "Load demo data" button.
- **Benchmark hook**: when the list's first frame with data is on screen, print exactly `SAVECOUNT list_ready <epoch_ms>` once per launch, from `WidgetsBinding.instance.addPostFrameCallback` after the data-bearing build (supported in DN per `widgets.md`).
- Must use `ListView.builder` in both apps (fair comparison). Do not use `FastList` for the benchmark build; optionally add a `FastList` variant behind a `--dart-define=LIST=fast` flag and report it separately.

### 2. Add / Edit subscription (pushed route, modal style)
- Fields: Name (TextField, autofocus), Price (`TextInputType.numberWithOptions(decimal: true)`), Currency (picker, default from settings), Cycle (`SegmentedControl` on DN / `SegmentedButton` in Flutter), First billing date (`showDatePicker`, native on DN), Free trial (Switch) → Trial ends (date picker), Category (picker: Streaming, Music, Cloud, Software, Fitness, News, Other), Remind me (0/1/3/7 days before), Notes (multiline).
- Validation: name required, price ≥ 0, trial end ≥ today when a trial. Inline error text, Save disabled until valid.
- Save → repository upsert → if reminders are on, (re)schedule a local notification → pop.

### 3. Detail (pushed route)
- Big name + price + cycle, next renewal date, "next 3 charges" list, monthly-equivalent cost, notes.
- **"Add to Calendar"** button → `DnCalendar.addEvent` (DN) with title "<name> renews" (or "<name> trial ends"), all-day on the next renewal date, recurrence matching the cycle (none for trials), alert `remindDaysBefore` days before, notes "<price> / <cycle> · Savecount". Show a native toast/snackbar or alert for `saved` / `launched` / `unavailable`; nothing for `canceled`.
  - Flutter baseline: use the pub.dev `add_2_calendar` package for parity, or omit the button and note it. Write which in decisions.
- Toggle "Remind me" → `dartnative_notifications` `show(at:)` scheduled at 9:00 local, `remindDaysBefore` days before the next renewal; cancel on toggle off/delete. Ask permission on first enable via `requestPermission()`. Flutter: `flutter_local_notifications`.
- "Mark as canceled" / "Reactivate", "Edit", "Delete" (with confirmation via native alert).

### 4. Upcoming (tab 2)
- Next 30 days, grouped by "This week", "Next week", "Later this month". Each row: date, name, amount. Footer: total due in 30 days.

### 5. Settings (tab 3)
- Default currency, default reminder days, "Load demo data", "Load 1,000 items (stress)", "Delete all data" (native confirm), About: "Built with DartNative <version>", links to the two GitHub repos (`dartnative_url_launcher`).

## Non-functional

- Light + dark mode follow the system.
- Dynamic type / font scaling doesn't clip the list rows at the largest accessibility size (check on device).
- VoiceOver/TalkBack: every button has a label; rows read "Netflix, 12 euros 99 per month, renews in 3 days".
- Cold start with 1,000 items stays usable (no blocking work before first frame; load from SQLite after the first frame shows the skeleton/empty header).
- No network permission needed. No analytics.

## Acceptance criteria

- Same seed data produces the same totals on both apps (unit test in core + a manual spot check, screenshot both).
- Every screen above exists in both apps; screenshots of each in light and dark, iPhone and Android, saved in `media/screenshots/`.
- Adding, editing, deleting, reminders and Add to Calendar work on both real phones.
- `dn analyze` / `flutter analyze` clean. Core tests pass.
