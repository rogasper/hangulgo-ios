import XCTest
@testable import HangulGO

final class HangulSpecAnalyzerTests: XCTestCase {

    func testExtractHangulTokensDeduplicatesAndIgnoresAscii() {
        let tokens = HangulSpecAnalyzer.extractHangulTokens(from: "POST /v1/송금: 송금 요청 시 잔액을 확인함.")
        XCTAssertEqual(tokens, ["송금", "요청", "시", "잔액을", "확인함"])
    }

    func testAnalyzeCoverageMatchesStemsAndCalculatesPercentage() {
        let known: Set<String> = ["송금", "잔액", "확인"]
        let report = HangulSpecAnalyzer.analyzeCoverage(
            text: "송금 잔액을 먼저 확인함",
            knownHangulWords: known
        )

        XCTAssertEqual(report.totalTokens, 4)
        XCTAssertEqual(report.knownTokens, ["송금", "잔액을", "확인함"])
        XCTAssertEqual(report.unknownTokens, ["먼저"])
        XCTAssertEqual(report.coveragePct, 75)
    }

    func testAutoBatchimBreakdownDescribesEachSyllable() {
        let breakdown = HangulSpecAnalyzer.autoBatchimBreakdown(for: "한도")
        XCTAssertEqual(breakdown, "한 (batchim ㄴ) + 도 (tanpa batchim)")
    }
}
