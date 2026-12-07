# Device log

## 2026-12-07 · iOS simulator (iPhone 17 Pro, iOS 26.2) · Xcode 27.2 · DartNative 1.10.1

Debug builds from `dn build ios --simulator --debug`. dn_calendar at `15342b8`, Savecount at `cd86c16`.
Simulator language was Spanish; it does not affect the results.

### dn_calendar example

| # | Step | Result |
|---|---|---|
| 1 | Timed event, editor pre-filled | Pass. No permission prompt. Title, 10:00–11:00 tomorrow, Dhaka, URL, notes, 15-min alert all present. |
| 2 | Add → result | `saved`, **no eventId**. iOS 17+ editor runs without calendar access, so `eventIdentifier` is nil. README corrected. |
| 3 | Cancel | Pass: `canceled` (after iOS's own "discard?" confirm). |
| 4 | All-day, UTC+6 | Pass: Dec 10 (today Dec 7 + 3). |
| 5 | All-day, UTC-5 (`SIMCTL_CHILD_TZ=America/New_York`; editor showed GMT-5) | Pass: Dec 10. Both zones are on the same calendar day at test time, so a run near midnight is still worth doing. |
| 6 | All-day, 3 days | Pass: Dec 14–16. |
| 7 | Monthly + end date | Pass in the editor: repeats monthly, ends Dec 31. |
| 8 | Alert 1 day before | Pass. |
| 9 | Emoji, Arabic, quotes, multi-line notes | Pass, intact. |
| 10 | Double tap | Pass: #2 `busy`. |
| — | Empty title | Pass: `ArgumentError: must not be empty`. |
| 11 | Hot restart with editor open | Not run (needs `dn run` attached). |
| 12 | Background with editor open, return, Save | Pass: `saved`. |
| 13 | Screen Time restriction | Not run (real phone). |
| 14 | iOS 15/16 permission path | Not run (no iOS 15/16 runtime installed). |

### Savecount DartNative (DN iOS column)

| # | Step | Result |
|---|---|---|
| 1 | Demo data totals | Pass: €117.99/month, €1,415.88/year, 9 active, + $30.00 USD. Matches `core_test.dart`. |
| 5 | Add to Calendar from Detail | Pass: all-day, monthly, 3-day alert; "Added to your calendar" shown. |
| 8 | Dark mode | Pass. |
| 2, 3, 6, 7, 9 | | Not run yet. |

### Real iPhone (iPhone 14 Pro, iOS 27.2.1) · release build, 2026-12-07

Before a license key was configured, both apps showed DartNative's "App Temporarily Unavailable"
license screen. With a Community key set via `dn config`, both launch.

dn_calendar, tapped by Taqi, results list checked from a screenshot:

| # | Result |
|---|---|
| 1–2 | Timed → `saved` (no eventId, as on the simulator); Timed → `canceled` |
| 4, 6 | All-day in 3 days → `saved`; 3 days long → `saved` |
| 7–8 | Monthly on the 31st → `saved` |
| 9 | Emoji, Arabic and quotes → `saved` |
| 10 | Double tap → #1 `canceled`, #2 `busy` (run twice, same both times) |
| — | Empty title → `ArgumentError: must not be empty` |
| 12 | Background with editor open, return, Save → `saved` |

No crashes. All results match the simulator run. Editor field contents were checked by Taqi by eye.

## 2026-12-07 · Android emulator (TaqLens_Pixel, Android 16, Google Play image) · debug builds

- dn_calendar example: launches, the license check passes. Tapping an event button hands off to Google
  Calendar, which first asks for a Google sign-in on this emulator, so the editor rows are blocked
  until an account is signed in.
- Savecount DN: row 1 demo totals pass (€117.99, €1,415.88/yr, 9 active, + $30.00 USD, same as iOS).
  Row 8 dark mode: a cold start in dark mode passes; **a live light→dark switch loses the header
  card's margins** (doc issue 5).

## Savecount DN, Android 16 emulator, 2026-12-07 (second pass)

| # | Step | Result |
|---|---|---|
| 2 | Add, edit, delete with undo | Add ✓, edit ✓, delete ✓. Undo ✗: DartNative maps SnackBar to a toast and doesn't wire actions yet (doc issue 6). Also found our own bug: the snackbar was never shown because the code checked the dismissed row's context after the delete; fixed in both apps. |
| 6 | Largest font (font_scale 2.0) | ✗ Rows in the Subscriptions list are clipped. A plain `ListTile` list in a test app is fine at the same scale, so the cause is in our row (Dismissible + Semantics + Row title) or how DartNative sizes it. Open. Flutter app is fine. |
| 7 | Screen reader label | Fixed our bug: the row label was read twice (custom label plus the children's text). Added `excludeSemantics: true` in both apps; the accessibility tree now has one label per row. Checked via the accessibility tree, not by listening to TalkBack. |
| 9 | 1,000 items | Loads; emulator frame stats show ~50% janky frames for DN, but emulator GPU numbers don't mean much. Needs a real phone. |
| 3, 4 | Reminders | Not tested (no debug "2 minutes ahead" option in the app). |
| Calendar rows (plugin, Android) | — | Skipped by Taqi (needs a Google sign-in on the emulator). |
