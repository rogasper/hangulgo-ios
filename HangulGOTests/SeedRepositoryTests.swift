import SwiftData
import XCTest
@testable import HangulGO

final class SeedRepositoryTests: XCTestCase {

    func testLoadPayloadDecodesAllSeedSections() throws {
        let payload = try SeedRepository.loadPayload(from: .main)

        XCTAssertEqual(payload.schemaVersion, "1.0.0")
        XCTAssertEqual(payload.domains.count, 8)
        XCTAssertEqual(payload.cards.count, 48)
        XCTAssertEqual(payload.specSentences.count, 5)
        XCTAssertEqual(payload.soundShiftCards.count, 6)
        XCTAssertEqual(payload.hvptProfiles.count, 4)
        XCTAssertEqual(payload.minimalPairDrills.count, 6)
        XCTAssertEqual(payload.dictationItems.count, 10)
        XCTAssertEqual(payload.heatmapItems.count, 10)
        XCTAssertEqual(payload.dailyTasks.count, 3)
    }

    @MainActor
    func testSeedIfNeededPopulatesSwiftDataIdempotently() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: VocabCardEntity.self,
            MasteryMetricEntity.self,
            DailyTaskEntity.self,
            UserProfileEntity.self,
            configurations: config
        )
        let context = ModelContext(container)

        _ = try SeedRepository.seedIfNeeded(into: context, bundle: .main)
        _ = try SeedRepository.seedIfNeeded(into: context, bundle: .main)

        let cards = try context.fetch(FetchDescriptor<VocabCardEntity>())
        let metrics = try context.fetch(FetchDescriptor<MasteryMetricEntity>())
        let tasks = try context.fetch(FetchDescriptor<DailyTaskEntity>())
        let profiles = try context.fetch(FetchDescriptor<UserProfileEntity>())

        XCTAssertEqual(cards.count, 48)
        XCTAssertEqual(cards.filter(\.inSRSDeck).count, 3)
        XCTAssertEqual(metrics.count, 10)
        XCTAssertEqual(tasks.count, 3)
        XCTAssertEqual(profiles.count, 1)

        let profile = try XCTUnwrap(profiles.first)
        XCTAssertEqual(profile.xp, 0)
        XCTAssertEqual(profile.streakDays, 0)
        let avgMastery = Int((Double(metrics.map(\.accuracyPct).reduce(0, +)) / Double(metrics.count)).rounded())
        XCTAssertEqual(avgMastery, 0)
        XCTAssertFalse(profile.isNoRomanizationActive(averageMasteryPct: avgMastery))
        XCTAssertTrue(profile.isNoRomanizationActive(averageMasteryPct: 85))
        XCTAssertFalse(profile.isNoRomanizationActive(averageMasteryPct: 80))
    }
}
