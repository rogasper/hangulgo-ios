import XCTest
@testable import HangulGO

final class WidgetSnapshotStoreTests: XCTestCase {

    func testSaveAndLoadRoundTripWithIsolatedDefaults() {
        let suiteName = "com.hangulgo.tests.widget.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            XCTFail("Could not create isolated UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let now = Date(timeIntervalSince1970: 1_760_000_000)
        let original = HangulGOWidgetSnapshot(
            hangul: "확인",
            spokenHangul: "화긴",
            romanization: "hwa-gin",
            meaningId: "Konfirmasi / verifikasi status",
            batchimBreakdown: "확 (ㄱ) + 인 (ㅇ) · Liaison [화긴]",
            tagKey: "송금",
            dueCount: 7,
            streakDays: 21,
            averageMasteryPct: 88,
            noRomanizationActive: true,
            freezeNewCards: true,
            updatedAt: now
        )

        WidgetSnapshotStore.save(original, defaults: defaults)
        let loaded = WidgetSnapshotStore.load(defaults: defaults, referenceDate: now)

        XCTAssertEqual(loaded, original)
    }

    func testFallbackSnapshotRotatesDeterministically() {
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = 1
        let day1 = Calendar.current.date(from: components)!
        let day2 = Calendar.current.date(byAdding: .day, value: 1, to: day1)!

        let first = WidgetSnapshotStore.fallbackSnapshot(for: day1)
        let firstAgain = WidgetSnapshotStore.fallbackSnapshot(for: day1)
        let second = WidgetSnapshotStore.fallbackSnapshot(for: day2)

        XCTAssertEqual(first, firstAgain)
        XCTAssertNotEqual(first.hangul, second.hangul)
    }

    func testDeepLinkParsing() {
        XCTAssertEqual(WidgetDeepLink.parse(WidgetDeepLink.fsrsReviewURL), .fsrsReview)
        XCTAssertEqual(WidgetDeepLink.parse(WidgetDeepLink.studyURL), .study(mode: 1))
        XCTAssertNil(WidgetDeepLink.parse(URL(string: "https://example.com/fsrs-review")!))
        XCTAssertNil(WidgetDeepLink.parse(URL(string: "hangulgo://unknown")!))
    }
}
