# Savecount: DartNative vs Flutter

The same app, a subscription and free-trial tracker, built twice from one
spec: once with [DartNative](https://dartnative.com) (real UIKit and Android
views, driven from Dart) and once with Flutter. Both share one pure-Dart core
for the models, the renewal math and the seed data, so the difference you see
is the UI framework.

Savecount is a real app of mine on the App Store and Google Play. This is a
local-only demo of it: no account, no sync, no payments.

| | |
|---|---|
| `apps/savecount_dn` | The DartNative app |
| `apps/savecount_flutter` | The Flutter baseline |
| `packages/savecount_core` | Shared models, billing math, money formatting, seed data (24 tests) |
| `bench/` | Benchmark scripts and, once measured, the results |
| `specs/` | What both apps must do, and how they are measured |
| `NOTES/` | Every place the two apps differ, and the DartNative doc issues I hit |

The calendar button uses [dn_calendar](https://github.com/t-t-tanzil/t-t-tanzil-dn_calendar),
a DartNative plugin I wrote for this: it opens the system "new event" editor
on iOS and Android.

## What the app does

- A list of subscriptions sorted by the next charge, with this month's and
  this year's total (per currency, never converted).
- Add and edit: name, price, currency, billing cycle, first charge, free
  trial and its end date, category, reminder, notes.
- Detail: the next three charges, a reminder at 9:00 a few days before each
  charge, and **Add to Calendar**.
- Upcoming: the next 30 days, by week.
- Settings: defaults, demo data, 1,000 items for the benchmark, delete all.

## Run it

```bash
# DartNative (https://dartnative.com/docs/getting_started)
cd apps/savecount_dn && dn pub get && dn run

# Flutter
cd apps/savecount_flutter && flutter pub get && flutter run

# Shared core tests
cd packages/savecount_core && dart test
```

## Results

Not measured yet: see [bench/RESULTS.md](bench/RESULTS.md). The numbers will
be release builds on real phones, median and p90, with the raw data, and they
will be reported as they come out, including anywhere Flutter is ahead.

## License

MIT. Not affiliated with DartNative or Presence Network Inc.
