# iPhone measurements

Release builds only: `dn build ios --release` / `flutter build ios --release`,
installed from Xcode with the Release scheme. Same iPhone for both apps.

## Cold launch (first frame)

1. Xcode → Open Developer Tool → Instruments → **App Launch** template.
2. Pick the iPhone and the app. Record; stop when the list shows. Repeat 21
   times, discard the first.
3. Read "Time to first frame" from each run into
   `bench/raw/<iPhone>_<app>_launch_<date>.csv` (`run,first_frame_ms,list_ready_ms`).

## Time to list (the `SAVECOUNT list_ready` line)

Run `xcrun devicectl device process launch --terminate-existing --console
--device <udid> <bundle id>` and note the launch time it prints; the app prints
`SAVECOUNT list_ready <epoch ms>`. Then check three screen recordings frame by
frame: the line must match the frame where rows appear. If it does not, report
the frame time instead and say so in RESULTS.md.

## Scrolling

Instruments → **Animation Hitches**, 1,000 items loaded, 20 flings down and
up by hand at a steady pace. Report the hitch time ratio (ms/s), 5 sessions.

## Memory

After the scroll session, Xcode's memory gauge (Debug navigator) or
`footprint <pid>`, 5 sessions.

## Size

Product → Archive → Distribute → Development, with "App Thinning: all
compatible device variants": read the size for the iPhone model from the
App Thinning Size Report.
