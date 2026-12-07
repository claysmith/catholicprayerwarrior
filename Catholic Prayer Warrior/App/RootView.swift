import SwiftUI

struct RootView: View {
    @Environment(PrayerStore.self) private var store
    @Environment(ReminderManager.self) private var reminders
    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("app_color_scheme") private var themePreference = ThemePreference.light.rawValue

    @State private var showSplash = true
    @State private var splashForcesDark = true

    private var preference: ThemePreference {
        ThemePreference(rawValue: themePreference) ?? .light
    }

    private var resolvedScheme: ColorScheme {
        switch preference {
        case .dark: .dark
        case .light: .light
        case .system: systemScheme
        }
    }

    private var palette: ThemePalette {
        ThemePalette.resolved(for: resolvedScheme)
    }

    var body: some View {
        ZStack {
            palette.background
                .ignoresSafeArea()

            MainTabView()

            if showSplash {
                SplashOverlay(
                    onBeginFade: { splashForcesDark = false },
                    onFinished: { showSplash = false }
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .environment(\.palette, palette)
        .tint(palette.accent)
        // Keep the status bar legible over the maroon splash, then restore the user's theme
        // while the splash is still opaque so no color snap is visible.
        .preferredColorScheme(splashForcesDark ? .dark : preference.colorScheme)
        .onAppear {
            store.refreshDay()
            Task { await reminders.refresh() }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            store.refreshDay()
            Task { await reminders.refresh() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            store.refreshDay()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in
            // The local day boundary moves when the device time zone changes.
            store.refreshDay()
        }
    }
}
