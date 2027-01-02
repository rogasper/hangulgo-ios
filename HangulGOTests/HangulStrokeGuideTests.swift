import XCTest
@testable import HangulGO

final class HangulStrokeGuideTests: XCTestCase {

    func testStrokeGuideCoversAll14BasicConsonantsAnd10BasicVowels() {
        let basicConsonants = HangulEngine.initialConsonants.filter { $0.group == .basic }.map(\.glyph)
        let basicVowels = HangulEngine.vowels.filter { $0.group == .basic }.map(\.glyph)

        XCTAssertEqual(basicConsonants.count, 14)
        XCTAssertEqual(basicVowels.count, 10)

        for glyph in basicConsonants + basicVowels {
            let strokes = HangulStrokeGuide.strokes(for: glyph)
            XCTAssertFalse(strokes.isEmpty, "Missing stroke guide for \(glyph)")
            for stroke in strokes {
                XCTAssertGreaterThanOrEqual(stroke.points.count, 2)
                for pt in stroke.points {
                    XCTAssertTrue((0.0...1.0).contains(pt.x), "x out of bounds for \(glyph)")
                    XCTAssertTrue((0.0...1.0).contains(pt.y), "y out of bounds for \(glyph)")
                }
            }
        }
    }

    func testEvaluateStrokeCoveragePassesMatchAndRejectsEmptyOrScribble() {
        let total = 100
        let core = (0..<total).map { $0 >= 10 && $0 < 30 }
        let tolerance = (0..<total).map { $0 >= 5 && $0 < 35 }

        let exact = HangulStrokeGuide.evaluateStrokeCoverage(templateCore: core, templateTolerance: tolerance, userInk: core)
        XCTAssertTrue(exact.passed)
        XCTAssertEqual(exact.scorePct, 100)

        let empty = HangulStrokeGuide.evaluateStrokeCoverage(templateCore: core, templateTolerance: tolerance, userInk: Array(repeating: false, count: total))
        XCTAssertFalse(empty.passed)
        XCTAssertEqual(empty.scorePct, 0)

        let scribble = HangulStrokeGuide.evaluateStrokeCoverage(templateCore: core, templateTolerance: tolerance, userInk: Array(repeating: true, count: total))
        XCTAssertFalse(scribble.passed)
        XCTAssertEqual(scribble.precisionPct, 30)
    }
}
