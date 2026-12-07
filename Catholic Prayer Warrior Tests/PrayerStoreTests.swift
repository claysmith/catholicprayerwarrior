import Foundation
import Testing
@testable import Catholic_Prayer_Warrior

@MainActor
private final class TestContext {
    let suiteName: String
    let defaults: UserDefaults
    var now: Date

    init() throws {
        suiteName = "PrayerStoreTests.\(UUID().uuidString)"
        defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        now = try #require(DateKey.date(from: "2026-12-07"))
    }

    func makeStore() -> PrayerStore {
        PrayerStore(defaults: defaults, now: { [unowned self] in self.now })
    }

    func cleanup() {
        defaults.removePersistentDomain(forName: suiteName)
    }
}

@Suite("PrayerStore")
@MainActor
struct PrayerStoreTests {
    @Test("Completing a daily prayer updates today's snapshot")
    func completingDailyPrayerUpdatesHistory() throws {
        let context = try TestContext()
        defer { context.cleanup() }
        let store = context.makeStore()
        let prayer = try #require(Prayer.prayer(withID: "memorare"))

        #expect(!store.isCompletedToday(prayer))

        store.toggle(prayer)
        #expect(store.isCompletedToday(prayer))
        #expect(store.history["2026-12-07"]?.completed == 1)
        #expect(store.history["2026-12-07"]?.total == Prayer.all.count)

        store.toggle(prayer)
        #expect(!store.isCompletedToday(prayer))
        #expect(store.history["2026-12-07"] == nil)
    }

    @Test("A counted prayer resets when the day rolls over")
    func countedPrayerResetsOnNewDay() throws {
        let context = try TestContext()
        defer { context.cleanup() }
        let store = context.makeStore()
        let angelus = try #require(Prayer.prayer(withID: "angelus"))

        store.increment(angelus)
        store.increment(angelus)
        #expect(store.countToday(angelus.id) == 2)
        #expect(store.isCompletedToday(angelus))

        context.now = try #require(DateKey.date(from: "2026-12-08"))
        store.refreshDay()

        #expect(store.countToday(angelus.id) == 0)
        #expect(!store.isCompletedToday(angelus))
        #expect(store.history["2026-12-08"] == nil)
        #expect(store.history["2026-12-07"]?.completed == 1)

        store.increment(angelus)
        #expect(store.countToday(angelus.id) == 1)
        #expect(store.history["2026-12-08"]?.completed == 1)
    }

    @Test("Streak counts consecutive days and keeps yesterday's streak alive")
    func streakCountsConsecutiveDays() throws {
        let context = try TestContext()
        defer { context.cleanup() }
        let store = context.makeStore()
        let prayer = try #require(Prayer.prayer(withID: "memorare"))

        store.toggle(prayer)
        #expect(store.streak().current == 1)

        context.now = try #require(DateKey.date(from: "2026-12-08"))
        store.refreshDay()
        #expect(store.streak().current == 1)

        store.toggle(prayer)
        #expect(store.streak().current == 2)
        #expect(store.streak().longest == 2)

        context.now = try #require(DateKey.date(from: "2026-12-10"))
        store.refreshDay()
        #expect(store.streak().current == 0)
        #expect(store.streak().longest == 2)
    }

    @Test("A completed day is complete in the week grid")
    func completedDayAppearsCompleteInWeek() throws {
        let context = try TestContext()
        defer { context.cleanup() }
        let store = context.makeStore()

        for prayer in Prayer.all {
            switch prayer.trackingType {
            case .daily: store.toggle(prayer)
            case .count: store.increment(prayer)
            }
        }

        let today = try #require(store.week().last)
        #expect(today.status == .complete)
        #expect(today.completed == Prayer.all.count)
        #expect(today.total == Prayer.all.count)

        let firstDaily = try #require(Prayer.all.first { $0.trackingType == .daily })
        store.toggle(firstDaily)

        let partialToday = try #require(store.week().last)
        #expect(partialToday.status == .partial)
        #expect(partialToday.completed == Prayer.all.count - 1)
    }

    @Test("The last selected prayer cannot be removed")
    func selectionCannotBecomeEmpty() throws {
        let context = try TestContext()
        defer { context.cleanup() }
        let store = context.makeStore()
        let firstID = try #require(Prayer.all.first).id

        for prayer in Prayer.all.dropFirst() {
            store.toggleSelection(prayer.id)
        }

        #expect(store.selectedIDs == [firstID])

        store.toggleSelection(firstID)
        #expect(store.selectedIDs == [firstID])
    }
}
