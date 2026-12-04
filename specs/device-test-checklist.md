# Device test checklist (real phones)

Builds and steps are prepared in advance. **Each row is tapped through on a real device** and marked pass/fail. Results go in `NOTES/device-log.md` with device, OS and build.

Simulators/emulators are fine for development. These rows need real hardware or real store-like conditions:

## dn_calendar example app

| # | Step | iPhone | Android |
|---|---|---|---|
| 1 | Timed event → editor opens pre-filled (title, times, notes, location) | | |
| 2 | Tap Add/Save → event appears in Calendar at the right time | saved + eventId | launched |
| 3 | Cancel / swipe down | canceled | (n/a) |
| 4 | All-day, single day, phone set to UTC+6 → correct date | | |
| 5 | All-day, single day, phone set to UTC-5 → correct date | | |
| 6 | All-day, 3 days → spans exactly 3 days | | |
| 7 | Monthly recurrence + end date → repeats, stops | | |
| 8 | Alert 1 day before → shows in the editor | | ignored (documented) |
| 9 | Emoji + Arabic title, multi-line notes with quotes → intact | | |
| 10 | Tap button twice quickly → second returns busy | | |
| 11 | Hot restart (`R`) with the editor open → no crash; then add again works | | |
| 12 | Background the app with the editor open, come back, Save → result arrives | | |
| 13 | Calendar app disabled (Android) / restricted via Screen Time (iOS) → unavailable, no crash | | |
| 14 | iOS 15 or 16 device/simulator if available: first call asks permission; deny → unavailable | | n/a |
| 15 | Samsung Calendar (if Samsung phone) as well as Google Calendar | n/a | |

## Savecount (both apps, both phones)

| # | Step | DN iOS | DN Android | Flutter iOS | Flutter Android |
|---|---|---|---|---|---|
| 1 | Load demo data → totals match the spec's expected numbers | | | | |
| 2 | Add, edit, delete with undo | | | | |
| 3 | Reminder scheduled for 2 min ahead (debug option) fires with app killed | | | | |
| 4 | Reminder survives a phone reboot (Android) | n/a | | n/a | |
| 5 | Add to Calendar from Detail | | | | |
| 6 | Largest accessibility font: rows don't clip | | | | |
| 7 | VoiceOver / TalkBack reads a row correctly | | | | |
| 8 | Dark mode | | | | |
| 9 | 1,000 items: scroll feels smooth (subjective, note it) | | | | |
