# AGENTS.md

Guidance for AI coding agents working in this repository. Keep it accurate when
the architecture, build setup, or conventions change.

## Project at a glance

Catholic Prayer Warrior is a native SwiftUI app: a daily prayer tracker and
prayer-book companion. It is a Swift port of an Expo/React Native app, and the
prayer content and maroon-and-gold branding come from that source.

- **Platforms:** iOS and iPadOS. The project does not declare native macOS or
  visionOS targets; Mac users can run the iPad build if "Designed for iPad"
  distribution is enabled. iPad supports all four orientations (required for App
  Store multitasking); iPhone is portrait-only.
- **Deployment target:** iOS 27.2
- **Language / tooling:** Swift 5 language mode, SwiftUI, Observation
- **Dependencies:** none — system frameworks only (`SwiftUI`, `Observation`,
  `UserNotifications`, `SafariServices`, `UIKit` for the Settings link)
- **Project file:** `Catholic Prayer Warrior.xcodeproj/project.xcproj` — Xcode's
  newer JSON project format, **not** a classic `project.pbxproj`
- **Bundle ID:** `com.claysmithr.catholicprayerwarrior`
- **Concurrency:** `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and
  `SWIFT_APPROACHABLE_CONCURRENCY = YES`; most code is implicitly main-actor
  isolated. Mark protocol witnesses such as notification delegate callbacks
  `nonisolated` when required.

## Repository layout

```
Catholic Prayer Warrior.xcodeproj/   # new-format JSON Xcode project
Catholic Prayer Warrior/             # app source (folder reference target member)
  App/                               # entry point, root, tabs, splash
  Models/                            # Prayer and DayRecord value types
  Data/PrayerData.swift              # static prayer content (single file)
  State/                             # PrayerStore, ReminderManager
  Design/Theme.swift                 # palette, typography, spacing, controls
  Features/Home|Prayer|About/        # screens
  Support/                           # Safari wrapper, launch storyboard
  Assets.xcassets/                   # AppIcon, SplashIcon, AccentColor
  PrivacyInfo.xcprivacy              # required-reason API declarations
Catholic Prayer Warrior Tests/       # Swift Testing unit tests (PrayerStore)
README.md
AGENTS.md
.gitignore                           # .DS_Store, .build/, DerivedData/, xcuserdata
```

The `Catholic Prayer Warrior/` folder is a folder reference with target
membership (a buildable folder), so **new `.swift` files placed anywhere under
it are compiled automatically**. The same applies to
`Catholic Prayer Warrior Tests/` for the test target. Do not hand-edit the
project file just to add a source file. Do not create a classic
`project.pbxproj` or convert the project format. Only edit `project.xcproj` when
changing build settings or targets.

## Build and verify

Build exactly as the README documents:

```bash
xcodebuild -project "Catholic Prayer Warrior.xcodeproj" \
  -scheme "Catholic Prayer Warrior" \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build/DerivedData \
  build
```

- There is a `Catholic Prayer Warrior Tests` target. Run it with:
  ```bash
  xcodebuild test -project "Catholic Prayer Warrior.xcodeproj" \
    -scheme "Catholic Prayer Warrior" \
    -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
    -derivedDataPath .build/DerivedData
  ```
  Tests use Swift Testing and an isolated `UserDefaults` suite plus the injected
  clock. Add coverage for new date-sensitive or persistence logic.
- Build artifacts stay in `.build/`, which is gitignored. Never commit them.
- For a concrete simulator, `-destination 'platform=iOS Simulator,name=iPhone 18 Pro'`
  is available on this machine.
- After a build, the app is at
  `.build/DerivedData/Build/Products/Debug-iphonesimulator/Catholic Prayer Warrior.app`.
- Verify behavior changes by building and exercising the simulator:
  `xcrun simctl install booted <app path>` then
  `xcrun simctl launch booted com.claysmithr.catholicprayerwarrior`.
- There are no `#Preview` blocks; add them only if the user asks for them.

## Architecture

### Dependency injection

`CatholicPrayerWarriorApp` owns `PrayerStore` and `ReminderManager` as
`@State` (both `@Observable`) and injects them with `.environment(...)`.
Views read them via `@Environment(PrayerStore.self)` /
`@Environment(ReminderManager.self)`. Do not introduce a singleton or a second
store instance. Use `@Bindable` only where bindings are actually needed.

### Theme

- `RootView` resolves the user preference (`app_color_scheme`, default light)
  into a `ThemePalette` and injects it through the custom
  `EnvironmentValues.palette` key.
- Views read the palette with `@Environment(\.palette) private var theme` and
  use semantic slots (`background`, `backgroundElement`, `accent`,
  `accentGold`, `prayerCard`, …). Never hard-code colors in feature views.
- Adding a palette slot means updating **both** `ThemePalette.light` and
  `ThemePalette.dark`, plus the struct's stored properties.
- Use `Spacing` and `Layout.maxContentWidth` (800 pt) rather than magic numbers;
  screens cap content width for iPad and use `.frame(maxWidth: .infinity)` to
  center.
- Shared controls: `AppText`, `ToggleSwitch`, `RadioIndicator` in
  `Design/Theme.swift`. Text uses `AppText` or the `.appFont(size:weight:relativeTo:)`
  modifier so it scales with Dynamic Type; icons keep fixed symbol sizes.
- The splash deliberately forces dark status-bar styling, then hands control to
  the user's preference while still opaque. Preserve that sequencing.

### Persistence and day rollover

All state is `UserDefaults` JSON — deliberately no SwiftData/Core Data. Keys are
defined in `PrayerStore.StorageKey`:

| Key | Shape |
|-----|-------|
| `prayer_days` | `[prayerID: "yyyy-MM-dd"]` |
| `prayer_counts` | `[prayerID: { date, count }]` |
| `prayer_history` | `[dateKey: { completed, total }]` |
| `selected_prayers` | `[prayerID]` |
| `app_color_scheme` | `"dark"`, `"light"`, or `"system"` |

Rules:

- Decoding is fail-soft: corrupt or missing data falls back to empty state.
  Keep Codable shapes compatible with existing stored JSON.
- **`prayer_days` is `[String: String]`** (last completion date), not a boolean.
- Counted prayers reset implicitly when `CountState.date != todayKey`; the
  stale entry is not deleted until the user changes the count.
- Every tracking mutation must call `ingestHistory()` so the streak grid and
  today's snapshot stay in sync. Removing the last completion on a day removes
  that day's history entry.
- Day rollover: `RootView` calls `store.refreshDay()` on appear, on scene
  activation, on `NSCalendarDayChanged`, and on `NSSystemTimeZoneDidChange`. Any
  new long-lived screen must not cache `todayKey`.
- `PrayerStore` takes an injectable `now` closure; use it (not `Date()` directly)
  for anything that determines today's key so day-boundary logic stays testable.
- `UserDefaults` is a required-reason API. `PrivacyInfo.xcprivacy` declares
  `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1`; keep the
  manifest in the target and update it if new required-reason APIs are added.
- Selection invariant: at least one prayer must remain selected
  (`toggleSelection` refuses to remove the last one). Stored IDs are filtered
  against `Prayer.all`; an empty/missing selection resolves to all prayers.
- Because the selection is persisted, adding a new prayer does not
  automatically select it for existing users. This is intentional; do not
  forcibly re-select all prayers on launch.

### Notifications

- `ReminderManager` derives enabled state from
  `UNUserNotificationCenter.pendingNotificationRequests()` rather than storing
  it. Identifiers are `prayer-reminder.<slot.id>`.
- Reminder times live in `ReminderSlot.all` (6/12/18 Angelus, 7 AM morning,
  9 PM evening) and are not user-configurable.
- Toggling handles authorization (request on first toggle) and refreshes
  afterward; keep the switch state derived from actual pending requests so it
  cannot drift. `togglingIDs` guards each slot while a toggle is in flight; the
  About screen disables that row so rapid taps cannot schedule conflicting
  operations.
- `NotificationDelegate` (set in the app initializer) shows banners while the
  app is foregrounded.
- If the user denied notifications, `AboutView` shows an "Open Settings" escape
  hatch. Keep that path working.

### Prayer content

- `Prayer.all` in `Data/PrayerData.swift` is the single source of truth; the
  file is long and mostly content. Keep prayer text verbatim when porting or
  formatting — do not "fix" wording, capitalization, or punctuation unless the
  user asks for a content change.
- Prayer `id` values are persisted contracts. **Never rename an `id`**; it
  would orphan completion history and selections.
- `TrackingType.daily` renders a checkbox; `.count` renders the +/- counter
  (currently only The Angelus).
- External prayers (`externalURL != nil`) open in `BrowserView` /
  `SFSafariViewController` from the home screen instead of pushing
  `PrayerDetailView`. The URL for Auxilium Christianorum is an App Store link.

### Navigation

`HomeView` owns a `NavigationStack(path:)` of `Prayer` values and hides the
navigation bar; `PrayerDetailView` hides the back button and tab bar and
provides its own Back control. Preserve this custom chrome unless redesigning
the screen.

## Conventions

- One primary type per file; place new screens under
  `Features/<Feature>/`, state under `State/`, models under `Models/`.
- Follow existing formatting: 4-space indent, `// MARK: -` sections, trailing
  commas in multi-line literals, `@Environment` properties grouped at the top.
- Use `@Observable` (Observation) for shared state, not `ObservableObject`.
- Prefer descriptive computed properties over inline logic in `body`.
- Custom controls need explicit accessibility labels (see `PrayerCardView`,
  `StreakCardView`, `AboutView`); `ToggleSwitch`/`RadioIndicator` themselves are
  hidden from accessibility because the row supplies the label.
- Use SF Symbols and system fonts; no custom font files or image assets beyond
  the existing app/splash icons.
- Keep the tone/content respectful and consistent with the Catholic devotion
  context.

## Do not

- Rename persisted keys, `Prayer` IDs, or `CountState`/`DaySnapshot` fields.
- Replace `UserDefaults` persistence or change storage format without an
  explicit request and a migration story.
- Add third-party packages or change the project format without asking.
- Remove existing tests or the test target. Extend them when changing
  `PrayerStore`, date handling, or persistence.
- Commit `.build/`, `DerivedData/`, or `xcuserdata/`.
- Regenerate or reformat `Data/PrayerData.swift` wholesale; make targeted edits
  only.
