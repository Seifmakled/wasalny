# CLAUDE.md — Wasalny

Guidance for Claude Code when working in this repo.

## What this is

A ride-hailing demo app (Uber-style UX, original design) built with Flutter.
Pure frontend — **no backend, no API keys**. All data is mock data; the map is a
custom-painted vector engine, not Google Maps. Targets: web (deployed via GitHub
Pages), Android, Windows.

## Commands

```powershell
flutter run -d chrome        # run the app (fastest target, zero setup)
flutter test                 # full test suite — ALWAYS run before finishing
flutter analyze              # must stay at 0 issues
dart format lib test         # formatting
flutter build web --release  # what CI does on every push to main
```

The Flutter SDK lives at `C:\Users\SeifMaklad\flutter` and is on the user PATH.

## Architecture

```
lib/
  main.dart                  # entry; theme + system chrome setup
  theme.dart                 # ALL design tokens live here (class W) + buildWasalnyTheme()
  data/mock.dart             # Place, RideOption, Driver, TripRecord + Cairo mock data, egp() formatter
  widgets/
    map.dart                 # StylizedMap: custom-painted vector city map, MapRoute,
                             # buildRoutePath(), trip-car positioning via PathMetrics
    ui.dart                  # shared primitives: Pressable, FloatingCircleButton,
                             # SectionHeader, PlaceRow, Tag, SheetGrabber
  screens/
    shell.dart               # bottom-nav scaffold (IndexedStack, 4 tabs)
    home_screen.dart         # "Where to?" pill, recents, suggestions, promos
    search_screen.dart       # pickup/destination rail + filtered place list
    ride_select_screen.dart  # map + DraggableScrollableSheet with ride tiers
    trip_screen.dart         # phase machine: finding → arriving → onTrip → arrived
    activity_screen.dart     # past trips w/ mini-map thumbnails
    services_screen.dart     # service grid
    account_screen.dart      # profile + settings list
```

Navigation is plain `Navigator.push`; no routing package, no state-management
package. Keep it that way unless asked.

## Design system (do not drift)

- Tokens only: every color comes from `W.*` in [lib/theme.dart](lib/theme.dart).
  Never hardcode hex values in screens.
- Uber-like monochrome: white surfaces, `W.ink` (near-black) primary actions,
  `W.gray100` pills/tiles. Accents (`W.green/blue/red/gold`) are semantic only.
- Type: Plus Jakarta Sans via google_fonts; headings w700–w800 with negative
  letter-spacing; prices use `FontFeature.tabularFigures()`.
- Spacing on a 4/8pt grid; radii via `W.rSm/rMd/rLg`.
- Currency: always `egp()` from mock.dart. Locations are Cairo-themed.
- Icons: Material icons only — never emoji.

## Hard-won gotchas (read before editing layouts)

1. **Never use `CrossAxisAlignment.stretch` on a Row inside a Column/ListView**
   (unbounded height → crash). On Flutter web, a layout crash during a mouse
   hover poisons `MouseTracker` and freezes ALL pointer input app-wide —
   it shows up as endless `mouse_tracker.dart:199` assertion spam.
2. `AnimationController.animateTo(x, duration: Duration.zero)` fires the
   `completed` status. The trip screen resets with `_car.value = 0` and its
   status listener is guarded by `_phase == _TripPhase.onTrip` for this reason.
3. Rows with text near fixed-width slots: test fonts (Ahem) render wider than
   real fonts — wrap tight badges in `FittedBox(fit: BoxFit.scaleDown)` and give
   chip rows a horizontal `SingleChildScrollView` when width can shrink.
4. `StylizedMap` with `ambientCars: true` animates forever —
   **`tester.pumpAndSettle()` will time out**. Use explicit
   `tester.pump(Duration(...))` in tests.
5. This project lives inside OneDrive. If a build fails with
   *"Flutter failed to delete a directory at build\flutter_assets"*, delete
   `build/` and retry (OneDrive sync lock).

## Testing expectations

[test/flow_test.dart](test/flow_test.dart) drives the complete ride flow
(home → search → select → trip phases → rating → home), simulated mouse hovers,
and tab switching. When you add a screen or interaction, extend this suite.
Trip-phase timings in tests: driver match at 2.6s, trip starts at 5.0s, car
animation lasts 14s — pump past these explicitly.

## Deploy

GitHub Pages serves the `gh-pages` branch at
https://seifmakled.github.io/wasalny/. To publish an update:

```powershell
flutter build web --release --base-href /wasalny/
# push build/web contents (plus a .nojekyll file) to the gh-pages branch
```

Keep `--base-href` in sync with the repo name if it ever changes.

Note: `.github/workflows/deploy.yml` exists locally but is NOT pushed — the
user's gh token lacks the `workflow` scope (pushes containing workflow files
get rejected). It's excluded via `.git/info/exclude`. If the user runs
`gh auth refresh -h github.com -s workflow`, remove that exclude entry and
push the workflow to enable CI auto-deploys (then switch Pages source back to
GitHub Actions and update the README deploy section).
