import XCTest
@testable import HangulGO

final class HangulEngineTests: XCTestCase {

    func testAssembleSyllableWithAndWithoutBatchim() {
        XCTAssertEqual(HangulEngine.assembleSyllable(initial: "ㅎ", vowel: "ㅗ", batchim: "ㄱ"), "혹")
        XCTAssertEqual(HangulEngine.assembleSyllable(initial: "ㅅ", vowel: "ㅗ", batchim: "ㅇ"), "송")
        XCTAssertEqual(HangulEngine.assembleSyllable(initial: "ㅇ", vowel: "ㅏ"), "아")
        XCTAssertEqual(HangulEngine.assembleSyllable(initial: "ㅎ", vowel: "ㅘ", batchim: "ㄴ"), "환")
        XCTAssertEqual(HangulEngine.assembleSyllable(initial: "ㅇ", vowel: "ㅐ", batchim: "ㄱ"), "액")
    }

    func testComposeJamoSequenceBuildsAllDictationTerms() {
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅅ", "ㅗ", "ㅇ", "ㄱ", "ㅡ", "ㅁ"]),
            ["송", "금"]
        )
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅎ", "ㅘ", "ㄴ", "ㅇ", "ㅠ", "ㄹ"]),
            ["환", "율"]
        )
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅎ", "ㅘ", "ㄱ", "ㅇ", "ㅣ", "ㄴ"]),
            ["확", "인"]
        )
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅈ", "ㅏ", "ㄴ", "ㅇ", "ㅐ", "ㄱ"]),
            ["잔", "액"]
        )
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅈ", "ㅓ", "ㅇ", "ㅅ", "ㅏ", "ㄴ"]),
            ["정", "산"]
        )
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅇ", "ㅕ", "ㄴ", "ㄷ", "ㅗ", "ㅇ"]),
            ["연", "동"]
        )
    }

    func testComposeJamoSequenceLookaheadPreventsWrongBatchimBeforeVowel() {
        XCTAssertEqual(
            HangulEngine.composeJamoSequence(["ㅎ", "ㅏ", "ㄴ", "ㅏ"]),
            ["하", "나"]
        )
    }

    func testDecomposeSyllableAndRomanize() {
        let decomposed = HangulEngine.decomposeSyllable("송")
        XCTAssertEqual(decomposed?.initial, "ㅅ")
        XCTAssertEqual(decomposed?.vowel, "ㅗ")
        XCTAssertEqual(decomposed?.batchim, "ㅇ")

        let openDecomposed = HangulEngine.decomposeSyllable("아")
        XCTAssertEqual(openDecomposed?.initial, "ㅇ")
        XCTAssertEqual(openDecomposed?.vowel, "ㅏ")
        XCTAssertEqual(openDecomposed?.batchim, "")

        XCTAssertEqual(HangulEngine.romanize(initial: "ㅎ", vowel: "ㅗ", batchim: "ㄱ"), "hok")
        XCTAssertEqual(HangulEngine.romanize(initial: "ㅇ", vowel: "ㅏ", batchim: ""), "a")
        XCTAssertEqual(HangulEngine.romanize(initial: "ㄲ", vowel: "ㅙ", batchim: "ㄳ"), "kkwaek")
    }

    func testCurriculumTablesCover100PercentOfModernHangul() {
        XCTAssertEqual(Set(HangulEngine.initialConsonants.map(\.glyph)), Set(HangulEngine.cho))
        XCTAssertEqual(Set(HangulEngine.vowels.map(\.glyph)), Set(HangulEngine.jung))
        XCTAssertEqual(Set(HangulEngine.batchims.map(\.glyph)), Set(HangulEngine.jong))
        XCTAssertEqual(HangulEngine.initialConsonants.count, 19)
        XCTAssertEqual(HangulEngine.vowels.count, 21)
        XCTAssertEqual(HangulEngine.batchims.count, 28)
    }
}
