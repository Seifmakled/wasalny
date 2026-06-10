<div align="center">

# 🚗 Wasalny

**A premium ride-hailing app built with Flutter — Uber-grade UX, zero API keys.**

[![Live Demo](https://img.shields.io/badge/Live_Demo-Try_it_in_your_browser-000000?style=for-the-badge&logo=googlechrome&logoColor=white)](https://seifmakled.github.io/wasalny/)

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

*Wasalny (وصّلني) — Arabic for "take me there".*

</div>

---

## ✨ What's inside

A complete ride-hailing experience, Cairo edition — every screen you'd expect
from a production ride app, in a clean black-on-white design language:

| Flow | Details |
| --- | --- |
| 🏠 **Home** | "Where to?" search pill with ride scheduler, recent destinations, suggestion tiles, promo banners, live map teaser |
| 🔍 **Search** | Pickup → destination connector rail, live-filtered Cairo landmarks |
| 🚙 **Ride selection** | Full-screen route map + draggable sheet with 5 tiers (Wasalny X, Comfort, XL, Scooter, Taxi), EGP pricing with promo strikethroughs |
| 🧭 **Live trip** | Driver matching → driver card with PIN, plate & rating → the car *visibly drives the route* → fare summary + star rating |
| 🧾 **Activity** | Past trips with mini-map thumbnails and one-tap rebook |
| 👤 **Services & Account** | Service grid, profile, membership banner, settings |

## 🗺️ The map needs no API key

The headline trick: the entire map is a **custom-painted vector engine**
([`lib/widgets/map.dart`](lib/widgets/map.dart)) — deterministic street grids,
parks, a Nile band, rounded route polylines, ambient drifting cars, and a trip
car that follows the route via `PathMetrics`. No Google Maps SDK, no tokens,
no billing account. Clone → run.

When you want real maps, swap `StylizedMap` for `google_maps_flutter` — the
rest of the app doesn't change.

## 🚀 Run it

```bash
git clone https://github.com/Seifmakled/wasalny.git
cd wasalny
flutter pub get
flutter run -d chrome     # or: flutter run (Android device/emulator)
```

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).
First launch fetches the Plus Jakarta Sans font once, then it's cached.

## 🧪 Tests

```bash
flutter test
```

The suite in [`test/flow_test.dart`](test/flow_test.dart) drives the **entire
ride flow** — home → search → destination → ride tier → driver match → trip →
rating → home — plus simulated mouse-hover sweeps (which once caught a
web-only input freeze) and bottom-nav switching.

## 🏗️ Architecture

```
lib/
├── main.dart                  # entry point + system chrome
├── theme.dart                 # design tokens (class W) + ThemeData
├── data/mock.dart             # places, ride tiers, driver, trip history
├── widgets/
│   ├── map.dart               # vector map engine + route builder
│   └── ui.dart                # Pressable, PlaceRow, Tag, sheet grabber…
└── screens/
    ├── shell.dart             # 4-tab bottom navigation
    ├── home_screen.dart
    ├── search_screen.dart
    ├── ride_select_screen.dart
    ├── trip_screen.dart       # finding → arriving → onTrip → arrived
    ├── activity_screen.dart
    ├── services_screen.dart
    └── account_screen.dart
```

No state-management or routing packages — plain `Navigator` and `setState`,
one dependency (`google_fonts`). Easy to read, easy to fork.

## 🌐 Deployment

The app is deployed to **GitHub Pages** from the `gh-pages` branch:

**Live demo → <https://seifmakled.github.io/wasalny/>**

To publish an update:

```bash
flutter build web --release --base-href /wasalny/
# then push the contents of build/web to the gh-pages branch
```

## 📄 License

Released under the [MIT License](LICENSE) — free to use, modify, and distribute.
