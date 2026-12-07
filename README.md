# Catholic Prayer Warrior

A native SwiftUI daily prayer companion for iPhone and iPad. It is a Swift
rewrite of the Expo/React Native Catholic Prayer Warrior app, with the same
prayer content, branding, and tracking model.

## Features

- **Twelve prayers** — full in-app text for internal devotions; external prayers
  (The Holy Rosary, Auxilium Christianorum) open in an in-app Safari view
- **Daily tracking** — checkbox for daily prayers, +/- counter for The Angelus
- **Daily selection** — choose which prayers appear on the home screen; the
  progress counter and streak follow the selection (at least one prayer must
  remain selected)
- **Streaks and history** — current streak, best streak, and a seven-day grid
  with complete / partial / none states
- **Daily reminders** — Angelus at 6 AM, noon, and 6 PM, plus Morning Prayer at
  7 AM and Evening Prayer at 9 PM, scheduled through
  `UNUserNotificationCenter`
- **Dark / Light / System themes**, defaulting to light
- **Animated maroon-and-gold splash** and an app icon matching the Expo build

## Requirements

- Xcode 27.2 or later (the project uses the newer JSON-based `.xcproj` format)
- iOS / iPadOS 27.2 deployment target
- No third-party dependencies — system frameworks only

## Structure

The app source lives in `Catholic Prayer Warrior/`; the project file sits at the
repository root. Paths below are relative to the source folder.

| Path | Purpose |
|------|---------|
| `App/CatholicPrayerWarriorApp.swift` | App entry point, environment setup |
| `App/RootView.swift` | Theme resolution, day rollover, splash presentation |
| `App/MainTabView.swift` | Prayers / About tabs |
| `App/SplashOverlay.swift` | Animated launch overlay |
| `Data/PrayerData.swift` | All prayer content (ported from the Expo source) |
| `Models/Prayer.swift` | Prayer, section, and step models |
| `Models/DayRecord.swift` | Date keys, history snapshots, streak models |
| `State/PrayerStore.swift` | Tracking, selection, history, streaks (persisted) |
| `State/ReminderManager.swift` | Notification authorization and scheduling |
| `Features/Home/` | Home screen, prayer card, streak card |
| `Features/Prayer/` | Full prayer detail screen |
| `Features/About/` | Appearance, prayer selection, reminders, credits |
| `Design/Theme.swift` | Palette, typography, spacing, shared controls |
| `Support/` | In-app browser, launch screen |
| `Assets.xcassets/` | App icon, splash icon, accent color |
| `PrivacyInfo.xcprivacy` | Required-reason API declarations |

The `Catholic Prayer Warrior Tests/` folder at the repository root contains the
unit tests for the tracking logic.

## How tracking works

- Each prayer has a `TrackingType`: `daily` prayers store the last date they
  were completed, while `count` prayers store a date and a count that resets
  when the date rolls over.
- After every change, `PrayerStore.ingestHistory()` writes today's
  `{ completed, total }` snapshot. Days with zero completions are removed from
  history.
- The current streak counts backward from today while consecutive days have at
  least one completed prayer; the best streak scans all history.
- The seven-day grid is derived from history snapshots (last seven days,
  including today).
- The day rolls over when the app becomes active, on `NSCalendarDayChanged`, and
  on `NSSystemTimeZoneDidChange`.

## Storage

State is stored in `UserDefaults` as JSON:

- `prayer_days` — `[prayerID: "yyyy-MM-dd"]` for daily prayers
- `prayer_counts` — `[prayerID: { date, count }]` for counted prayers
- `prayer_history` — `[dateKey: { completed, total }]` daily snapshots
- `selected_prayers` — selected prayer IDs (defaults to all valid prayers when
  nothing is stored)
- `app_color_scheme` — `"dark"`, `"light"`, or `"system"`

## Building and running

Open `Catholic Prayer Warrior.xcodeproj` in Xcode 27.2+ and run, or build from
the command line:

```bash
xcodebuild -project "Catholic Prayer Warrior.xcodeproj" \
  -scheme "Catholic Prayer Warrior" \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build/DerivedData \
  build
```

To install and launch on a booted simulator:

```bash
xcrun simctl boot "iPhone 18 Pro"  # skip if already booted
open -a Simulator
xcrun simctl install booted \
  ".build/DerivedData/Build/Products/Debug-iphonesimulator/Catholic Prayer Warrior.app"
xcrun simctl launch booted com.claysmithr.catholicprayerwarrior
```

Bundle ID: `com.claysmithr.catholicprayerwarrior`. Code signing is automatic
with the existing development team; set your own team when running on a device.

## Testing

`PrayerStore` has a unit-test target covering daily completion, counted-prayer
reset, streak behavior, the seven-day grid, and the selection invariant:

```bash
xcodebuild test -project "Catholic Prayer Warrior.xcodeproj" \
  -scheme "Catholic Prayer Warrior" \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath .build/DerivedData
```

The tests use Swift Testing with an isolated `UserDefaults` suite and an
injected clock. Also exercise the UI in the simulator for notification
scheduling and appearance changes.

## Credits

Prayer text was ported from the Expo implementation's `src/data/prayers.ts`.
Made by Clay Smith at [claysweb.design](https://claysweb.design), 2026.
