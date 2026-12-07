import Foundation

enum TrackingType: String, Hashable, Codable {
    case daily
    case count
}

struct PrayerStep: Hashable {
    let label: String
    let text: String
}

struct PrayerSection: Hashable {
    let title: String
    let steps: [PrayerStep]
}

struct Prayer: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let externalURL: URL?
    let trackingType: TrackingType
    let sections: [PrayerSection]

    var isExternal: Bool { externalURL != nil }
}

extension Prayer {
    static func prayer(withID id: String) -> Prayer? {
        all.first { $0.id == id }
    }
}
