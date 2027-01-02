import SwiftData
import XCTest
@testable import HangulGO

final class FSRSReminderSchedulerTests: XCTestCase {
    func testNextTriggerDateComponentsValidTime() {
        let components = FSRSReminderScheduler.nextTriggerDateComponents(hour: 19, minute: 30)
        XCTAssertEqual(components.hour, 19)
        XCTAssertEqual(components.minute, 30)
    }

    func testNextTriggerDateComponentsClampsOutOfRange() {
        let low = FSRSReminderScheduler.nextTriggerDateComponents(hour: -5, minute: -10)
        XCTAssertEqual(low.hour, 0)
        XCTAssertEqual(low.minute, 0)

        let high = FSRSReminderScheduler.nextTriggerDateComponents(hour: 42, minute: 99)
        XCTAssertEqual(high.hour, 23)
        XCTAssertEqual(high.minute, 59)
    }

    @MainActor
    func testWritingProgressAndProfilePersistenceInSwiftData() throws {
        let schema = Schema(HangulGOSchema.models)
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        let profile = UserProfileEntity(displayName: "Rogas", xp: 120, streakDays: 3, reminderEnabled: true, reminderHour: 21, reminderMinute: 0)
        let progress = WritingProgressEntity(glyph: "ㄱ", repCount: 3, rewarded: true)
        context.insert(profile)
        context.insert(progress)
        try context.save()

        let fetchedProfiles = try context.fetch(FetchDescriptor<UserProfileEntity>())
        let fetchedProgress = try context.fetch(FetchDescriptor<WritingProgressEntity>())

        XCTAssertEqual(fetchedProfiles.first?.displayName, "Rogas")
        XCTAssertEqual(fetchedProfiles.first?.reminderEnabled, true)
        XCTAssertEqual(fetchedProfiles.first?.reminderHour, 21)
        XCTAssertEqual(fetchedProgress.first?.glyph, "ㄱ")
        XCTAssertEqual(fetchedProgress.first?.repCount, 3)
        XCTAssertEqual(fetchedProgress.first?.rewarded, true)

        // Simulate reset keeping displayName & reminder preferences
        for item in fetchedProgress { context.delete(item) }
        fetchedProfiles.first?.xp = 0
        fetchedProfiles.first?.streakDays = 0
        try context.save()

        XCTAssertEqual(try context.fetch(FetchDescriptor<WritingProgressEntity>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<UserProfileEntity>()).first?.displayName, "Rogas")
        XCTAssertEqual(try context.fetch(FetchDescriptor<UserProfileEntity>()).first?.xp, 0)
    }
}
