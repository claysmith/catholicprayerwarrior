import SwiftUI

struct HomeView: View {
    @Environment(PrayerStore.self) private var store
    @Environment(\.palette) private var theme

    @State private var path: [Prayer] = []
    @State private var browserItem: BrowserItem?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 0) {
                    header
                    StreakCardView()
                        .padding(.horizontal, Spacing.three)
                    prayerList
                        .padding(.top, Spacing.three)
                        .padding(.bottom, Spacing.five)
                }
                .frame(maxWidth: Layout.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .background(theme.background)
            .navigationDestination(for: Prayer.self) { prayer in
                PrayerDetailView(prayer: prayer)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $browserItem) { item in
            BrowserView(url: item.url)
                .ignoresSafeArea()
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: Spacing.one) {
            AppText("Prayers", style: .subtitle)
            AppText(subtitleText, style: .small, color: theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Spacing.four)
        .padding(.top, Spacing.four)
        .padding(.bottom, Spacing.four)
    }

    private var subtitleText: String {
        if store.allCompletedToday {
            return "All prayers completed today — Deus vult!"
        }
        return "\(store.completedToday) of \(store.totalToday) prayed today"
    }

    // MARK: - Prayer list

    private var prayerList: some View {
        LazyVStack(spacing: Spacing.two) {
            ForEach(store.selectedPrayers) { prayer in
                PrayerCardView(
                    prayer: prayer,
                    isCompleted: store.isCompletedToday(prayer),
                    count: store.countToday(prayer.id),
                    onOpen: { open(prayer) },
                    onToggle: { store.toggle(prayer) },
                    onIncrement: { store.increment(prayer) },
                    onDecrement: { store.decrement(prayer) }
                )
            }
        }
        .padding(.horizontal, Spacing.three)
    }

    private func open(_ prayer: Prayer) {
        if let url = prayer.externalURL {
            browserItem = BrowserItem(url: url)
        } else {
            path.append(prayer)
        }
    }
}
