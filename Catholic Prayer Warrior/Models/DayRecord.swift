import Foundation

// MARK: - Date keys

enum DateKey {
    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// `TimeZone.current` is a snapshot, so refresh it on each access. Otherwise
    /// traveling across time zones leaves the day boundary stale until relaunch.
    private static var currentFormatter: DateFormatter {
        formatter.timeZone = .current
        return formatter
    }

    static func string(from date: Date) -> String {
        currentFormatter.string(from: date)
    }

    static func date(from key: String) -> Date? {
        currentFormatter.date(from: key)
    }
}

// MARK: - History models

struct DaySnapshot: Codable, Hashable {
    var completed: Int
    var total: Int
}

struct DayRecord: Identifiable, Hashable {
    enum Status {
        case complete
        case partial
        case empty
    }

    let dateKey: String
    let weekday: String
    let weekdayName: String
    let completed: Int
    let total: Int
    let status: Status
    let isToday: Bool

    var id: String { dateKey }
}

struct StreakSummary {
    let current: Int
    let longest: Int
}
