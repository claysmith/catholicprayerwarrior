import Foundation
import Observation
import UserNotifications

struct ReminderSlot: Identifiable, Hashable {
    let id: String
    let label: String
    let body: String
    let hour: Int
    let minute: Int

    var timeLabel: String {
        let period = hour < 12 ? "AM" : "PM"
        var displayHour = hour % 12
        if displayHour == 0 { displayHour = 12 }
        return "\(displayHour):\(String(format: "%02d", minute)) \(period)"
    }

    static let all: [ReminderSlot] = [
        ReminderSlot(
            id: "angelus-morning",
            label: "Angelus — Morning",
            body: "The Angel of the Lord declared unto Mary. Pray the Angelus.",
            hour: 6,
            minute: 0
        ),
        ReminderSlot(
            id: "angelus-noon",
            label: "Angelus — Noon",
            body: "Behold the handmaid of the Lord. Pray the Angelus.",
            hour: 12,
            minute: 0
        ),
        ReminderSlot(
            id: "angelus-evening",
            label: "Angelus — Evening",
            body: "And the Word was made flesh. Pray the Angelus.",
            hour: 18,
            minute: 0
        ),
        ReminderSlot(
            id: "daily-morning",
            label: "Morning Prayer",
            body: "Begin your day with prayer. Make your Morning Offering.",
            hour: 7,
            minute: 0
        ),
        ReminderSlot(
            id: "daily-evening",
            label: "Evening Prayer",
            body: "End your day with prayer. Reflect on the day and pray.",
            hour: 21,
            minute: 0
        ),
    ]
}

@Observable
final class ReminderManager {
    private(set) var enabledIDs: Set<String> = []
    private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    /// Slots with a toggle in flight; used to prevent overlapping add/remove calls.
    private(set) var togglingIDs: Set<String> = []

    private let center = UNUserNotificationCenter.current()
    private static let identifierPrefix = "prayer-reminder."

    init() {
        Task { await refresh() }
    }

    var notificationsDenied: Bool {
        authorizationStatus == .denied
    }

    func isEnabled(_ slot: ReminderSlot) -> Bool {
        enabledIDs.contains(slot.id)
    }

    func isToggling(_ slot: ReminderSlot) -> Bool {
        togglingIDs.contains(slot.id)
    }

    func refresh() async {
        authorizationStatus = await center.notificationSettings().authorizationStatus
        let pending = await center.pendingNotificationRequests()
        enabledIDs = Set(
            pending.compactMap { request in
                guard request.identifier.hasPrefix(Self.identifierPrefix) else { return nil }
                return String(request.identifier.dropFirst(Self.identifierPrefix.count))
            }
        )
    }

    func toggle(_ slot: ReminderSlot) async {
        guard !togglingIDs.contains(slot.id) else { return }
        togglingIDs.insert(slot.id)
        defer { togglingIDs.remove(slot.id) }

        if isEnabled(slot) {
            center.removePendingNotificationRequests(withIdentifiers: [Self.identifier(for: slot)])
        } else {
            guard await ensureAuthorization() else {
                await refresh()
                return
            }
            do {
                try await center.add(Self.request(for: slot))
            } catch {
                // Scheduling failed; the refresh below keeps the switch off.
            }
        }
        await refresh()
    }

    private func ensureAuthorization() async -> Bool {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            do {
                let granted = try await center.requestAuthorization(options: [.alert, .sound])
                authorizationStatus = await center.notificationSettings().authorizationStatus
                return granted
            } catch {
                authorizationStatus = await center.notificationSettings().authorizationStatus
                return false
            }
        @unknown default:
            return false
        }
    }

    private static func identifier(for slot: ReminderSlot) -> String {
        identifierPrefix + slot.id
    }

    private static func request(for slot: ReminderSlot) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "Catholic Prayer Warrior"
        content.body = slot.body
        content.sound = .default
        content.userInfo = ["reminderId": slot.id]

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: slot.hour, minute: slot.minute),
            repeats: true
        )

        return UNNotificationRequest(
            identifier: identifier(for: slot),
            content: content,
            trigger: trigger
        )
    }
}

/// Presents prayer reminders while the app is in the foreground.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
