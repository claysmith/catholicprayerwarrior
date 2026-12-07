import SwiftUI
import UserNotifications

@main
struct CatholicPrayerWarriorApp: App {
    @State private var store = PrayerStore()
    @State private var reminders = ReminderManager()

    init() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(reminders)
        }
    }
}
