import Foundation
import Observation

@Observable
final class PrayerStore {
    struct CountState: Codable, Hashable {
        var date: String
        var count: Int
    }

    private enum StorageKey {
        static let days = "prayer_days"
        static let counts = "prayer_counts"
        static let history = "prayer_history"
        static let selection = "selected_prayers"
    }

    private let defaults: UserDefaults
    private let now: () -> Date

    private(set) var days: [String: String]
    private(set) var counts: [String: CountState]
    private(set) var history: [String: DaySnapshot]
    private(set) var selectedIDs: Set<String>
    private(set) var todayKey: String

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        self.days = Self.decode([String: String].self, from: defaults.data(forKey: StorageKey.days)) ?? [:]
        self.counts = Self.decode([String: CountState].self, from: defaults.data(forKey: StorageKey.counts)) ?? [:]
        self.history = Self.decode([String: DaySnapshot].self, from: defaults.data(forKey: StorageKey.history)) ?? [:]
        self.todayKey = DateKey.string(from: now())

        let allIDs = Set(Prayer.all.map(\.id))
        let storedSelection = Self.decode([String].self, from: defaults.data(forKey: StorageKey.selection)) ?? []
        let validSelection = storedSelection.filter(allIDs.contains)
        self.selectedIDs = validSelection.isEmpty ? allIDs : Set(validSelection)

        ingestHistory()
    }

    // MARK: - Selection

    var selectedPrayers: [Prayer] {
        Prayer.all.filter { selectedIDs.contains($0.id) }
    }

    var totalToday: Int {
        selectedPrayers.count
    }

    func isSelected(_ id: String) -> Bool {
        selectedIDs.contains(id)
    }

    func toggleSelection(_ id: String) {
        if selectedIDs.contains(id) {
            // Never allow an empty daily routine.
            guard selectedIDs.count > 1 else { return }
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
        save(Array(selectedIDs).sorted(), forKey: StorageKey.selection)
        ingestHistory()
    }

    // MARK: - Daily tracking

    var completedToday: Int {
        selectedPrayers.filter(isCompletedToday).count
    }

    var allCompletedToday: Bool {
        totalToday > 0 && completedToday == totalToday
    }

    func isCompletedToday(_ prayer: Prayer) -> Bool {
        switch prayer.trackingType {
        case .daily:
            return days[prayer.id] == todayKey
        case .count:
            return countToday(prayer.id) > 0
        }
    }

    func countToday(_ prayerID: String) -> Int {
        guard let state = counts[prayerID], state.date == todayKey else { return 0 }
        return state.count
    }

    func toggle(_ prayer: Prayer) {
        guard prayer.trackingType == .daily else { return }
        if days[prayer.id] == todayKey {
            days.removeValue(forKey: prayer.id)
        } else {
            days[prayer.id] = todayKey
        }
        save(days, forKey: StorageKey.days)
        ingestHistory()
    }

    func increment(_ prayer: Prayer) {
        guard prayer.trackingType == .count else { return }
        counts[prayer.id] = CountState(date: todayKey, count: countToday(prayer.id) + 1)
        save(counts, forKey: StorageKey.counts)
        ingestHistory()
    }

    func decrement(_ prayer: Prayer) {
        guard prayer.trackingType == .count else { return }
        let current = countToday(prayer.id)
        guard current > 0 else { return }
        if current == 1 {
            counts.removeValue(forKey: prayer.id)
        } else {
            counts[prayer.id] = CountState(date: todayKey, count: current - 1)
        }
        save(counts, forKey: StorageKey.counts)
        ingestHistory()
    }

    // MARK: - Day rollover

    /// Rolls the store over at midnight and refreshes today's history snapshot.
    func refreshDay() {
        let currentKey = DateKey.string(from: now())
        if currentKey != todayKey {
            todayKey = currentKey
        }
        ingestHistory()
    }

    // MARK: - History

    func ingestHistory() {
        let snapshot = DaySnapshot(completed: completedToday, total: totalToday)
        if snapshot.completed == 0 {
            if history.removeValue(forKey: todayKey) != nil {
                save(history, forKey: StorageKey.history)
            }
        } else if history[todayKey] != snapshot {
            history[todayKey] = snapshot
            save(history, forKey: StorageKey.history)
        }
    }

    func streak() -> StreakSummary {
        var current = 0
        if (history[todayKey]?.completed ?? 0) > 0 {
            current = 1
        }

        if let today = DateKey.date(from: todayKey) {
            var cursor = today
            while true {
                guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: cursor) else {
                    break
                }
                cursor = previous
                let key = DateKey.string(from: cursor)
                guard let entry = history[key], entry.completed > 0 else { break }
                current += 1
            }
        }

        var longest = 0
        var run = 0
        var previousDate: Date?
        let activeKeys = history
            .filter { $0.value.completed > 0 }
            .keys
            .sorted()

        for key in activeKeys {
            guard let date = DateKey.date(from: key) else { continue }
            if let previousDate {
                let difference = Calendar.current.dateComponents([.day], from: previousDate, to: date).day ?? 0
                run = difference == 1 ? run + 1 : 1
            } else {
                run = 1
            }
            longest = max(longest, run)
            previousDate = date
        }

        longest = max(longest, current)
        return StreakSummary(current: current, longest: longest)
    }

    func week() -> [DayRecord] {
        let weekdayLabels = ["S", "M", "T", "W", "T", "F", "S"]
        let today = DateKey.date(from: todayKey) ?? Date()
        var records: [DayRecord] = []

        for offset in stride(from: 6, through: 0, by: -1) {
            guard let date = Calendar.current.date(byAdding: .day, value: -offset, to: today) else {
                continue
            }
            let key = DateKey.string(from: date)
            let entry = history[key]
            let completed = entry?.completed ?? 0
            let total = entry?.total ?? 0

            let status: DayRecord.Status
            if completed > 0 && total > 0 && completed >= total {
                status = .complete
            } else if completed > 0 {
                status = .partial
            } else {
                status = .empty
            }

            let weekdayIndex = Calendar.current.component(.weekday, from: date) - 1
            let safeWeekdayIndex = max(0, min(weekdayLabels.count - 1, weekdayIndex))
            records.append(
                DayRecord(
                    dateKey: key,
                    weekday: weekdayLabels[safeWeekdayIndex],
                    weekdayName: date.formatted(.dateTime.weekday(.wide)),
                    completed: completed,
                    total: total,
                    status: status,
                    isToday: key == todayKey
                )
            )
        }

        return records
    }

    // MARK: - Persistence

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func decode<T: Decodable>(_ type: T.Type, from data: Data?) -> T? {
        guard let data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
