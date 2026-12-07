import SwiftUI

struct StreakCardView: View {
    @Environment(PrayerStore.self) private var store
    @Environment(\.palette) private var theme

    private var streak: StreakSummary { store.streak() }
    private var week: [DayRecord] { store.week() }

    var body: some View {
        VStack(spacing: Spacing.three) {
            HStack(spacing: 0) {
                streakBlock(value: streak.current, label: "Current streak", color: theme.accent)
                Rectangle()
                    .fill(Color.primary.opacity(0.1))
                    .frame(width: 1)
                    .padding(.vertical, Spacing.one)
                streakBlock(value: streak.longest, label: "Best", color: theme.accentGold)
            }
            .frame(minHeight: 56)

            HStack(spacing: 0) {
                ForEach(week) { day in
                    dayDot(day)
                        .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: Spacing.three) {
                legendItem(color: theme.accentGold, label: "All prayers")
                legendItem(color: theme.accent, label: "Some")
                legendItem(color: theme.backgroundSelected, label: "None")
            }
        }
        .padding(Spacing.three)
        .background {
            RoundedRectangle(cornerRadius: Spacing.three, style: .continuous)
                .fill(theme.backgroundElement)
        }
    }

    private func streakBlock(value: Int, label: String, color: Color) -> some View {
        VStack(spacing: Spacing.one) {
            Text(label.uppercased())
                .appFont(size: 11, weight: .semibold, relativeTo: .caption2)
                .tracking(0.5)
                .foregroundStyle(theme.textSecondary)

            HStack(alignment: .firstTextBaseline, spacing: Spacing.one) {
                Text("\(value)")
                    .appFont(size: 28, weight: .semibold, relativeTo: .title)
                    .foregroundStyle(color)
                Text(value == 1 ? "day" : "days")
                    .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                    .foregroundStyle(theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func dayDot(_ day: DayRecord) -> some View {
        ZStack {
            Circle()
                .fill(fillColor(for: day.status))
            if day.isToday {
                Circle()
                    .strokeBorder(theme.accent, lineWidth: 2)
            }
            Text(day.weekday)
                .appFont(size: 13, weight: .bold, relativeTo: .caption)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(day.status == .empty ? theme.textSecondary : theme.background)
        }
        .frame(width: 34, height: 34)
        .accessibilityLabel(accessibilityLabel(for: day))
    }

    private func fillColor(for status: DayRecord.Status) -> Color {
        switch status {
        case .complete: theme.accentGold
        case .partial: theme.accent
        case .empty: theme.backgroundSelected
        }
    }

    private func accessibilityLabel(for day: DayRecord) -> String {
        let dayName = day.isToday ? "Today" : day.weekdayName
        switch day.status {
        case .complete: return "\(dayName): all prayers completed"
        case .partial: return "\(dayName): \(day.completed) of \(day.total) prayers"
        case .empty: return "\(dayName): no prayers"
        }
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: Spacing.one) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
            Text(label)
                .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                .foregroundStyle(theme.textSecondary)
        }
    }
}
