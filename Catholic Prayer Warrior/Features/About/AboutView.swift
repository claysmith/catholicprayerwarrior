import SwiftUI
#if os(iOS)
import UIKit
#endif

struct AboutView: View {
    @Environment(PrayerStore.self) private var store
    @Environment(ReminderManager.self) private var reminders
    @Environment(\.palette) private var theme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @AppStorage("app_color_scheme") private var themePreference = ThemePreference.light.rawValue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                introSection
                appearanceSection
                dailyPrayersSection
                remindersSection
                footer
            }
            .frame(maxWidth: Layout.maxContentWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(theme.background)
        .task {
            await reminders.refresh()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await reminders.refresh() }
        }
    }

    // MARK: - Header

    private var header: some View {
        AppText("About", style: .subtitle)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.four)
            .padding(.top, Spacing.four)
            .padding(.bottom, Spacing.four)
    }

    private var introSection: some View {
        section {
            Text("Catholic Prayer Warrior is a daily prayer companion app. Track your daily prayers and grow in faith.")
                .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                .foregroundStyle(theme.textSecondary)
                .lineSpacing(4)
        }
    }

    // MARK: - Appearance

    private var appearanceSection: some View {
        section(title: "Appearance") {
            card {
                ForEach(ThemePreference.allCases) { option in
                    Button {
                        themePreference = option.rawValue
                    } label: {
                        HStack(spacing: Spacing.two) {
                            Text(option.label)
                                .appFont(size: 16, weight: .medium, relativeTo: .body)
                                .foregroundStyle(theme.text)
                            Spacer(minLength: Spacing.two)
                            RadioIndicator(isSelected: themePreference == option.rawValue)
                        }
                        .padding(.vertical, Spacing.three)
                        .padding(.horizontal, Spacing.three)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(option.label) appearance")
                    .accessibilityAddTraits(themePreference == option.rawValue ? .isSelected : [])
                }
            }
        }
    }

    // MARK: - Daily prayers

    private var dailyPrayersSection: some View {
        section(
            title: "Daily Prayers",
            description: "Choose which prayers to include in your daily routine. The home screen and progress counter only show selected prayers."
        ) {
            card {
                ForEach(Prayer.all) { prayer in
                    let isOn = store.isSelected(prayer.id)
                    let isLastSelected = store.selectedIDs.count == 1 && isOn

                    Button {
                        store.toggleSelection(prayer.id)
                    } label: {
                        settingsRowLabel(
                            title: prayer.title,
                            subtitle: isLastSelected ? "At least one prayer required" : nil,
                            isOn: isOn
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(prayer.title), \(isOn ? "included" : "excluded")")
                }
            }
        }
    }

    // MARK: - Reminders

    private var remindersSection: some View {
        section(
            title: "Prayer Reminders",
            description: "Receive daily notifications to remind you to pray."
        ) {
            if reminders.notificationsDenied {
                card {
                    VStack(alignment: .leading, spacing: Spacing.two) {
                        Text("Notifications are turned off for this app. Enable them in Settings to receive prayer reminders.")
                            .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                            .foregroundStyle(theme.textSecondary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        #if os(iOS)
                        Button {
                            openNotificationSettings()
                        } label: {
                            Text("Open Settings")
                                .appFont(size: 14, weight: .semibold, relativeTo: .footnote)
                                .foregroundStyle(theme.accent)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        #endif
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.three)
                }
            } else {
                card {
                    ForEach(ReminderSlot.all) { slot in
                        Button {
                            Task { await reminders.toggle(slot) }
                        } label: {
                            settingsRowLabel(
                                title: slot.label,
                                subtitle: slot.timeLabel,
                                isOn: reminders.isEnabled(slot)
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(reminders.isToggling(slot))
                        .accessibilityLabel(
                            "\(slot.label), \(slot.timeLabel), \(reminders.isEnabled(slot) ? "on" : "off")"
                        )
                    }
                }
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: Spacing.one) {
            Text("Made by Clay Smith at [claysweb.design](https://claysweb.design)")
                .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                .foregroundStyle(theme.textSecondary)
                .tint(Brand.link)
                .multilineTextAlignment(.center)

            Text("(c) 2026")
                .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                .foregroundStyle(theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Spacing.four)
        .padding(.bottom, Spacing.six)
    }

    // MARK: - Building blocks

    private func section<Content: View>(
        title: String? = nil,
        description: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.two) {
            if let title {
                Text(title)
                    .appFont(size: 14, weight: .bold, relativeTo: .footnote)
                    .foregroundStyle(theme.text)
            }
            if let description {
                Text(description)
                    .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                    .foregroundStyle(theme.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            content()
        }
        .padding(.horizontal, Spacing.four)
        .padding(.bottom, Spacing.five)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background {
            RoundedRectangle(cornerRadius: Spacing.three, style: .continuous)
                .fill(theme.backgroundElement)
        }
        .clipShape(RoundedRectangle(cornerRadius: Spacing.three, style: .continuous))
    }

    private func settingsRowLabel(
        title: String,
        subtitle: String?,
        isOn: Bool
    ) -> some View {
        HStack(spacing: Spacing.two) {
            VStack(alignment: .leading, spacing: Spacing.half) {
                Text(title)
                    .appFont(size: 16, weight: .medium, relativeTo: .body)
                    .foregroundStyle(theme.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                if let subtitle {
                    Text(subtitle)
                        .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                        .foregroundStyle(theme.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: Spacing.two)

            ToggleSwitch(isOn: isOn)
        }
        .padding(.vertical, Spacing.three)
        .padding(.horizontal, Spacing.three)
        .contentShape(Rectangle())
    }

    private func openNotificationSettings() {
        #if os(iOS)
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
        #endif
    }
}
