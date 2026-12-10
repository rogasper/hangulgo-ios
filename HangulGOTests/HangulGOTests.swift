import XCTest
@testable import HangulGO

final class HangulGOTests: XCTestCase {

    func testSeedJsonIsBundledAndValid() throws {
        let url = try XCTUnwrap(
            Bundle.main.url(forResource: "fintech_korean_seed", withExtension: "json"),
            "fintech_korean_seed.json must be bundled inside HangulGO"
        )
        let data = try Data(contentsOf: url)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertEqual(json["schema_version"] as? String, "1.0.0")
        XCTAssertEqual((json["domains"] as? [Any])?.count, 5)
        XCTAssertEqual((json["cards"] as? [Any])?.count, 12)
        XCTAssertEqual((json["spec_sentences"] as? [Any])?.count, 3)

        let summary = try SeedSummary.loadFromBundle().get()
        XCTAssertEqual(summary.schemaVersion, "1.0.0")
        XCTAssertEqual(summary.cardsCount, 12)
        XCTAssertEqual(summary.specCount, 3)
        XCTAssertEqual(summary.domainsCount, 5)
    }
}
