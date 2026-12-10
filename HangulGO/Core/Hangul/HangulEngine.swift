import Foundation

enum VowelLayoutType: String, Sendable {
    case right
    case bottom
}

struct InitialConsonantOption: Identifiable, Hashable, Sendable {
    let glyph: String
    let rom: String
    let hint: String

    var id: String { glyph }
}

struct VowelOption: Identifiable, Hashable, Sendable {
    let glyph: String
    let rom: String
    let orient: String
    let layoutType: VowelLayoutType

    var id: String { glyph }
}

struct BatchimOption: Identifiable, Hashable, Sendable {
    let glyph: String
    let label: String
    let rom: String
    let sound: String

    var id: String { glyph.isEmpty ? "EMPTY" : glyph }
}

/// Pure Unicode Hangul syllable composition, decomposition, and curriculum tables.
/// Formula: 0xAC00 + (ci * 21 + vi) * 28 + bi
enum HangulEngine: Sendable {
    static let cho: [String] = [
        "ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ",
        "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"
    ]

    static let jung: [String] = [
        "ㅏ", "ㅐ", "ㅑ", "ㅒ", "ㅓ", "ㅔ", "ㅕ", "ㅖ", "ㅗ", "ㅘ",
        "ㅙ", "ㅚ", "ㅛ", "ㅜ", "ㅝ", "ㅞ", "ㅟ", "ㅠ", "ㅡ", "ㅢ", "ㅣ"
    ]

    static let jong: [String] = [
        "", "ㄱ", "ㄲ", "ㄳ", "ㄴ", "ㄵ", "ㄶ", "ㄷ", "ㄹ", "ㄺ",
        "ㄻ", "ㄼ", "ㄽ", "ㄾ", "ㄿ", "ㅀ", "ㅁ", "ㅂ", "ㅄ", "ㅅ",
        "ㅆ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"
    ]

    static let initialConsonants: [InitialConsonantOption] = [
        InitialConsonantOption(glyph: "ㄱ", rom: "g/k", hint: "g/k"),
        InitialConsonantOption(glyph: "ㄴ", rom: "n", hint: "n"),
        InitialConsonantOption(glyph: "ㄷ", rom: "d/t", hint: "d/t"),
        InitialConsonantOption(glyph: "ㄹ", rom: "r/l", hint: "r/l"),
        InitialConsonantOption(glyph: "ㅁ", rom: "m", hint: "m"),
        InitialConsonantOption(glyph: "ㅂ", rom: "b/p", hint: "b/p"),
        InitialConsonantOption(glyph: "ㅅ", rom: "s", hint: "s"),
        InitialConsonantOption(glyph: "ㅇ", rom: "(bisu)", hint: "bisu"),
        InitialConsonantOption(glyph: "ㅈ", rom: "j", hint: "j"),
        InitialConsonantOption(glyph: "ㅎ", rom: "h", hint: "h")
    ]

    static let vowels: [VowelOption] = [
        VowelOption(glyph: "ㅏ", rom: "a", orient: "Kanan (Vertikal)", layoutType: .right),
        VowelOption(glyph: "ㅓ", rom: "eo", orient: "Kanan (Vertikal)", layoutType: .right),
        VowelOption(glyph: "ㅗ", rom: "o", orient: "Bawah (Horizontal)", layoutType: .bottom),
        VowelOption(glyph: "ㅜ", rom: "u", orient: "Bawah (Horizontal)", layoutType: .bottom),
        VowelOption(glyph: "ㅡ", rom: "eu", orient: "Bawah (Horizontal)", layoutType: .bottom),
        VowelOption(glyph: "ㅣ", rom: "i", orient: "Kanan (Vertikal)", layoutType: .right),
        VowelOption(glyph: "ㅐ", rom: "ae", orient: "Kanan (Vertikal)", layoutType: .right)
    ]

    static let batchims: [BatchimOption] = [
        BatchimOption(glyph: "", label: "Kosong", rom: "", sound: "Suku terbuka (C+V)"),
        BatchimOption(glyph: "ㄱ", label: "ㄱ", rom: "k", sound: "Bunyi -k tertahan"),
        BatchimOption(glyph: "ㄴ", label: "ㄴ", rom: "n", sound: "Bunyi -n"),
        BatchimOption(glyph: "ㄹ", label: "ㄹ", rom: "l", sound: "Bunyi -l (lidah naik)"),
        BatchimOption(glyph: "ㅁ", label: "ㅁ", rom: "m", sound: "Bunyi -m"),
        BatchimOption(glyph: "ㅂ", label: "ㅂ", rom: "p", sound: "Bunyi -p tertahan"),
        BatchimOption(glyph: "ㅅ", label: "ㅅ", rom: "t", sound: "Bunyi -t tertahan"),
        BatchimOption(glyph: "ㅇ", label: "ㅇ", rom: "ng", sound: "Bunyi -ng sengau")
    ]

    private static let hangulBase: UInt32 = 0xAC00
    private static let hangulEnd: UInt32 = 0xD7A3

    static func assembleSyllable(initial: String, vowel: String, batchim: String = "") -> String {
        guard
            let ci = cho.firstIndex(of: initial),
            let vi = jung.firstIndex(of: vowel),
            let bi = jong.firstIndex(of: batchim)
        else {
            return "\(initial)\(vowel)\(batchim)"
        }
        let codePoint = hangulBase + UInt32((ci * 21 + vi) * 28 + bi)
        guard let scalar = UnicodeScalar(codePoint) else {
            return "\(initial)\(vowel)\(batchim)"
        }
        return String(scalar)
    }

    static func composeJamoSequence(_ jamos: [String]) -> [String] {
        var blocks: [String] = []
        var i = 0
        while i < jamos.count {
            let ch = jamos[i]
            if let ci = cho.firstIndex(of: ch),
               i + 1 < jamos.count,
               let vi = jung.firstIndex(of: jamos[i + 1]) {
                var bi = 0
                var step = 2
                if i + 2 < jamos.count,
                   let candBi = jong.firstIndex(of: jamos[i + 2]) {
                    let nextIsVowel = i + 3 < jamos.count && jung.contains(jamos[i + 3])
                    if candBi > 0 && !nextIsVowel {
                        bi = candBi
                        step = 3
                    }
                }
                let codePoint = hangulBase + UInt32((ci * 21 + vi) * 28 + bi)
                if let scalar = UnicodeScalar(codePoint) {
                    blocks.append(String(scalar))
                } else {
                    blocks.append(ch)
                }
                i += step
            } else {
                blocks.append(ch)
                i += 1
            }
        }
        return blocks
    }

    static func decomposeSyllable(_ character: Character) -> (initial: String, vowel: String, batchim: String)? {
        guard let scalar = character.unicodeScalars.first, character.unicodeScalars.count == 1 else {
            return nil
        }
        let value = scalar.value
        guard value >= hangulBase, value <= hangulEnd else {
            return nil
        }
        let offset = Int(value - hangulBase)
        let ci = offset / (21 * 28)
        let vi = (offset % (21 * 28)) / 28
        let bi = offset % 28
        return (cho[ci], jung[vi], jong[bi])
    }

    static func romanize(initial: String, vowel: String, batchim: String = "") -> String {
        let lead: String
        if initial == "ㅇ" {
            lead = ""
        } else if let cObj = initialConsonants.first(where: { $0.glyph == initial }) {
            lead = String(cObj.rom.split(separator: "/").first ?? "")
        } else {
            lead = ""
        }

        let mid = vowels.first(where: { $0.glyph == vowel })?.rom ?? ""
        let tail = batchims.first(where: { $0.glyph == batchim })?.rom ?? ""
        return "\(lead)\(mid)\(tail)"
    }
}
