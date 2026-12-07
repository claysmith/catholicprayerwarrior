import SwiftUI

struct PrayerCardView: View {
    let prayer: Prayer
    let isCompleted: Bool
    let count: Int
    let onOpen: () -> Void
    let onToggle: () -> Void
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    @Environment(\.palette) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.one) {
            HStack(spacing: Spacing.two) {
                Button(action: onOpen) {
                    HStack(spacing: Spacing.two) {
                        icon
                        text
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if prayer.isExternal {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: 28, height: 28)
                        .accessibilityHidden(true)
                }

                if prayer.trackingType == .daily {
                    Button(action: onToggle) {
                        checkbox
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(
                        isCompleted
                            ? "Mark \(prayer.title) as not prayed today"
                            : "Mark \(prayer.title) as prayed today"
                    )
                }
            }

            if prayer.trackingType == .count {
                counter
                    .padding(.top, Spacing.one)
            }
        }
        .padding(Spacing.three)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Spacing.three, style: .continuous)
                .fill(theme.prayerCard)
                .overlay {
                    RoundedRectangle(cornerRadius: Spacing.three, style: .continuous)
                        .strokeBorder(theme.accentGold.opacity(0.2), lineWidth: 1)
                }
        }
        .animation(.easeInOut(duration: 0.15), value: isCompleted)
    }

    private var icon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Spacing.two, style: .continuous)
                .fill(theme.accentGold.opacity(0.1))
                .frame(width: 40, height: 40)
            Image(systemName: "book.fill")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(theme.accentGold)
        }
        .accessibilityHidden(true)
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: Spacing.half) {
            Text(prayer.title)
                .appFont(size: 16, weight: .semibold, relativeTo: .body)
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.leading)

            Text(prayer.summary)
                .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                .foregroundStyle(theme.textSecondary)
                .lineSpacing(2)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var checkbox: some View {
        ZStack {
            Circle()
                .fill(isCompleted ? theme.accentGold : Color.clear)
                .overlay {
                    Circle()
                        .strokeBorder(isCompleted ? theme.accentGold : theme.textSecondary, lineWidth: 2)
                }
            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(theme.background)
            }
        }
        .frame(width: 28, height: 28)
        .contentShape(Circle())
    }

    private var counter: some View {
        HStack(spacing: Spacing.one) {
            Spacer(minLength: 0)

            Button(action: onDecrement) {
                counterButton(
                    systemName: "minus",
                    tint: count > 0 ? theme.accentGold : theme.textSecondary
                )
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Decrease times prayed")

            Text("\(count)")
                .appFont(size: 14, weight: .bold, relativeTo: .footnote)
                .foregroundStyle(count > 0 ? theme.accentGold : theme.textSecondary)
                .padding(.horizontal, 10)
                .frame(minWidth: 36, minHeight: 28)
                .background {
                    Capsule()
                        .fill(theme.backgroundElement)
                        .overlay {
                            Capsule()
                                .strokeBorder(
                                    count > 0 ? theme.accentGold : theme.textSecondary,
                                    lineWidth: 1.5
                                )
                        }
                }
                .contentTransition(.numericText())
                .accessibilityLabel("\(count) times prayed today")

            Button(action: onIncrement) {
                counterButton(systemName: "plus", tint: theme.accentGold)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Increase times prayed")
        }
    }

    private func counterButton(systemName: String, tint: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(tint)
            .frame(width: 28, height: 28)
            .background {
                Circle()
                    .strokeBorder(theme.accentGold.opacity(0.3), lineWidth: 1.5)
            }
            .contentShape(Circle())
    }
}
