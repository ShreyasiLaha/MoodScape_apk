# MoodScape

Mood-based hidden-place discovery with OpenStreetMap, real-time Overpass search, favorites, and a global SOS safety flow. UI tokens are loaded from the **Verdant Sanctuary** Stitch export at build time.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+ (Dart 3)
- Android Studio / Xcode (for device emulators) or Chrome (web, limited GPS)
- Network access (Overpass, Nominatim, OSM tiles, Stitch CDN images)
- Stitch export folder alongside the app (see [Design system](#design-system-stitch))

## Repository layout

```
moodcape_app/
├── stitch_moodscape_explorer_ui/     # Stitch HTML + DESIGN.md (required for exact tokens)
│   └── stitch_moodscape_explorer_ui/
│       └── verdant_sanctuary/
│           └── DESIGN.md
└── moodscape/                        # Flutter app (this project)
    ├── android/                      # Manifest + permissions
    ├── ios/                          # Info.plist location strings
    ├── assets/
    ├── lib/
    │   ├── app/                      # MaterialApp, navigation, responsive, theme loader
    │   ├── core/                     # Shared theme + glass/hero widgets
    │   ├── models/
    │   ├── pages/                    # Landing, selector, results, saved
    │   ├── providers/                # AppState (Provider)
    │   ├── services/                 # GPS, geocoding, Overpass, storage, SOS, tile cache
    │   ├── utils/                    # Constants, design_extractor, debounce
    │   └── widgets/
    ├── test/
    └── pubspec.yaml
```

## Setup

1. Clone or copy the repo so `stitch_moodscape_explorer_ui` sits next to `moodscape/` (path in `lib/utils/constants.dart`).
2. Install dependencies and run:

```bash
cd moodscape
flutter pub get
flutter run
```

3. **First launch:** grant location when prompted (or search a city manually on the Selector screen). Pick a mood, then tap **Find Places**.

### Design system (Stitch)

On startup, `main.dart` calls `MoodscapeTheme.loadFromStitch()`, which reads:

`../stitch_moodscape_explorer_ui/stitch_moodscape_explorer_ui/verdant_sanctuary/DESIGN.md`

and merges colors, typography, spacing, and radii from screen HTML exports. If the folder is missing, built-in defaults matching the Stitch spec are used (logged in debug).

| Token | Value |
|-------|--------|
| Primary | `#061B0E` |
| Background | `#FCF9F8` |
| Accent | `#CBA72F` / `#E9C349` |
| SOS | `#BA1A1A` |
| Headlines | Playfair Display |
| Body / labels | Inter |

## Platform configuration

### Android (`android/app/src/main/AndroidManifest.xml`)

- `INTERNET`
- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`

### iOS (`ios/Runner/Info.plist`)

- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`

## Architecture

| Layer | Responsibility |
|-------|----------------|
| **AppState** | Selection, discovery, favorites, overlays (SOS / settings / feedback) |
| **PlacesService** | Live [Overpass API](https://wiki.openstreetmap.org/wiki/Overpass_API) queries; catalog fallback only when Overpass returns nothing |
| **GeocodingService** | Nominatim search + reverse geocode |
| **LocationService** | `geolocator` GPS with timeout |
| **StorageService** | `shared_preferences`: bookmarks, visit order, settings, places cache |
| **MapTileCache** | Disk-cached OSM tiles via `flutter_map_cache` |

## Testing guide

Run all automated tests:

```bash
cd moodscape
flutter test
```

### Feature checklist (manual + automated)

| Feature | How to verify |
|---------|----------------|
| **Stitch design load** | Place `DESIGN.md` in Stitch path; run app — colors/fonts match export. `flutter test` → `Stitch animation tokens are defined`. |
| **Location required** | Open Selector without GPS/search → **Find Places** disabled. `flutter test` → `discover requires confirmed location`. |
| **GPS location** | Tap GPS on Selector; chip shows city. Test: `GPS location resolves to a display name`. |
| **Manual search** | Type “Seattle”, pick result. Tests: `manual Nominatim search`, `debounced location search`. |
| **Mood selection** | Choose mood + companion + time; footer chips update. Test: `Adventure + Friends + Afternoon enables discovery`. |
| **Overpass discovery** | Tap **Find Places** on device with network — results are OSM places (ids like `osm-node-*`). Test: `discover loads places`. |
| **Results map** | Results screen: pulsing user marker + clustered place markers on OSM map. |
| **Search filter** | Filter bar on results; debounced 300ms. Test: `real-time search filter`. |
| **Favorites** | Heart on card; **Saved** tab; restart app — still saved. Test: `favorite toggles and persists`. |
| **SOS any screen** | SOS FAB on landing, selector, results, saved → full-screen countdown. |
| **PIN cancel** | During countdown, cancel → enter PIN `8842` (default) or your saved PIN. Test: `SOS PIN cancel`. |
| **Settings persist** | Settings overlay: name, contacts, PIN → kill app → reload. Test: `settings contacts and PIN persist`. |
| **Responsive** | Resize window: mobile &lt;600px, tablet 600–1200, desktop &gt;1200. Test: `responsive breakpoints`. |
| **Offline / errors** | Airplane mode after cache — offline banner + cached places; retry on discovery errors. |
| **Feedback** | Feedback overlay → rating stored in preferences. |

### SOS default PIN

`8842` (`AppConstants.defaultSafetyPin`) until you set a custom 4–6 digit PIN in Settings.

## Troubleshooting

| Issue | Fix |
|-------|-----|
| **Design looks generic** | Confirm `stitch_moodscape_explorer_ui/.../DESIGN.md` exists relative to `moodscape/`. Run from `moodscape/` directory. |
| **Find Places disabled** | Set location: GPS button or search ≥2 characters and select a result. |
| **No places / Overpass error** | Check internet; Overpass can rate-limit — wait and tap Retry. Cached results show with offline banner. |
| **Location permission denied** | Android: Settings → App → Permissions. iOS: Settings → MoodScape → Location. |
| **Map tiles blank** | Internet required first load; tiles cache to temp dir after. |
| **White screen on Chrome** | Fixed: web uses in-memory tile cache (no `path_provider`). Use **Windows** target for full disk cache + Stitch file loading. |
| **Images not loading** | Hero/place art uses Google CDN URLs; needs network. |
| **SOS SMS not sending** | Simulator cannot send SMS; test on a physical device with `url_launcher`. |
| **Build errors** | `flutter clean && flutter pub get`. Ensure Flutter 3.x / Dart 3. |
| **`flutter test` fails** | Run from `moodscape/` folder, not repo root. |

## Critical requirements (verified)

- [x] Design tokens read from Stitch folder path (`AppConstants.stitchDesignMd`)
- [x] Colors, fonts, spacing from Stitch `DESIGN.md` + HTML fallbacks
- [x] Location required (GPS or Nominatim) before `discoverPlaces()`
- [x] Places from real Overpass API (`PlacesService._fetchFromOverpass`)
- [x] Map: user marker + clustered place markers
- [x] Favorites persist (`shared_preferences`)
- [x] SOS overlay from any screen (root `Stack` in `app.dart`)
- [x] PIN cancellation (`validatePin` + `SosOverlay`)
- [x] Settings save/load via `StorageService`
- [x] Responsive breakpoints (`lib/app/responsive.dart`)
- [x] API error handling + loading states
- [x] Debounced search, list recycling, tile/image caching (performance pass)

## Scripts

```bash
flutter analyze    # Static analysis
flutter test       # Unit + flow tests
flutter run -d chrome   # Web (GPS limited)
```

## License

Private / educational use. OpenStreetMap data © OpenStreetMap contributors. Respect [Nominatim usage policy](https://operations.osmfoundation.org/policies/nominatim/) and [Overpass fair use](https://wiki.openstreetmap.org/wiki/Overpass_API).
