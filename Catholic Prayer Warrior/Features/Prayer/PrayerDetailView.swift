import SwiftUI

struct PrayerDetailView: View {
    let prayer: Prayer

    @Environment(\.palette) private var theme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                ForEach(Array(prayer.sections.enumerated()), id: \.offset) { _, section in
                    sectionView(section)
                }
            }
            .frame(maxWidth: Layout.maxContentWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding(.bottom, Spacing.five)
        }
        .scrollIndicators(.hidden)
        .background(theme.background)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: Spacing.one) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: Spacing.one) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                    }
                    .foregroundStyle(theme.textSecondary)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")

                Spacer()
            }
            .padding(.bottom, Spacing.two)

            Text(prayer.title)
                .appFont(size: 32, weight: .semibold, relativeTo: .title)
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Text(prayer.summary)
                .appFont(size: 14, weight: .medium, relativeTo: .footnote)
                .italic()
                .foregroundStyle(theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Spacing.four)
        .padding(.top, Spacing.three)
        .padding(.bottom, Spacing.four)
    }

    // MARK: - Sections

    private func sectionView(_ section: PrayerSection) -> some View {
        VStack(alignment: .leading, spacing: Spacing.three) {
            HStack(spacing: Spacing.two) {
                Circle()
                    .fill(theme.accentGold)
                    .frame(width: 6, height: 6)
                Text(section.title)
                    .appFont(size: 14, weight: .bold, relativeTo: .footnote)
                    .foregroundStyle(theme.accentGold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, Spacing.two)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(theme.accentGold.opacity(0.2))
                    .frame(height: 0.5)
            }

            VStack(alignment: .leading, spacing: Spacing.three) {
                ForEach(Array(section.steps.enumerated()), id: \.offset) { _, step in
                    VStack(alignment: .leading, spacing: Spacing.one) {
                        Text(step.label.uppercased())
                            .appFont(size: 14, weight: .semibold, relativeTo: .footnote)
                            .tracking(0.5)
                            .foregroundStyle(theme.accent)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(step.text)
                            .appFont(size: 16, weight: .medium, relativeTo: .body)
                            .foregroundStyle(theme.text)
                            .lineSpacing(4)
                            .padding(.trailing, Spacing.two)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                    .padding(.bottom, Spacing.two)
                }
            }
        }
        .padding(.horizontal, Spacing.four)
        .padding(.bottom, Spacing.four)
    }
}
