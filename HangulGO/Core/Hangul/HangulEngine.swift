import Foundation

enum VowelLayoutType: String, Sendable {
    case right
    case bottom
    case compound
}

enum ConsonantGroup: String, CaseIterable, Sendable {
    case basic
    case double
}

enum VowelGroup: String, CaseIterable, Sendable {
    case basic
    case compound
}

enum BatchimGroup: String, CaseIterable, Sendable {
    case common
    case otherSingle
    case double
}

struct InitialConsonantOption: Identifiable, Hashable, Sendable {
    let glyph: String
    let rom: String
    let hint: String
    let group: ConsonantGroup

    var id: String { glyph }
}

struct VowelOption: Identifiable, Hashable, Sendable {
    let glyph: String
    let rom: String
    let orient: String
    let layoutType: VowelLayoutType
    let group: VowelGroup

    var id: String { glyph }
}

struct BatchimOption: Identifiable, Hashable, Sendable {
    let glyph: String
    let label: String
    let rom: String
    let sound: String
    let group: BatchimGroup

    var id: String { glyph.isEmpty ? "EMPTY" : glyph }
}

/// Pure Unicode Hangul syllable composition, decomposition, and complete modern Hangul tables
/// (19 initial consonants, 21 vowels, 27 batchims = 11,172 modern Hangul syllables).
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

    // Complete 19 initial consonants (14 basic + 5 tense/double)
    static let initialConsonants: [InitialConsonantOption] = [
        InitialConsonantOption(glyph: "ㄱ", rom: "g/k", hint: "g/k", group: .basic),
        InitialConsonantOption(glyph: "ㄴ", rom: "n", hint: "n", group: .basic),
        InitialConsonantOption(glyph: "ㄷ", rom: "d/t", hint: "d/t", group: .basic),
        InitialConsonantOption(glyph: "ㄹ", rom: "r/l", hint: "r/l", group: .basic),
        InitialConsonantOption(glyph: "ㅁ", rom: "m", hint: "m", group: .basic),
        InitialConsonantOption(glyph: "ㅂ", rom: "b/p", hint: "b/p", group: .basic),
        InitialConsonantOption(glyph: "ㅅ", rom: "s", hint: "s", group: .basic),
        InitialConsonantOption(glyph: "ㅇ", rom: "(bisu)", hint: "bisu", group: .basic),
        InitialConsonantOption(glyph: "ㅈ", rom: "j", hint: "j", group: .basic),
        InitialConsonantOption(glyph: "ㅊ", rom: "ch", hint: "ch", group: .basic),
        InitialConsonantOption(glyph: "ㅋ", rom: "k", hint: "k'", group: .basic),
        InitialConsonantOption(glyph: "ㅌ", rom: "t", hint: "t'", group: .basic),
        InitialConsonantOption(glyph: "ㅍ", rom: "p", hint: "p'", group: .basic),
        InitialConsonantOption(glyph: "ㅎ", rom: "h", hint: "h", group: .basic),
        InitialConsonantOption(glyph: "ㄲ", rom: "kk", hint: "kk", group: .double),
        InitialConsonantOption(glyph: "ㄸ", rom: "tt", hint: "tt", group: .double),
        InitialConsonantOption(glyph: "ㅃ", rom: "pp", hint: "pp", group: .double),
        InitialConsonantOption(glyph: "ㅆ", rom: "ss", hint: "ss", group: .double),
        InitialConsonantOption(glyph: "ㅉ", rom: "jj", hint: "jj", group: .double)
    ]

    // Complete 21 vowels (10 basic + 11 compound/diphthongs)
    static let vowels: [VowelOption] = [
        VowelOption(glyph: "ㅏ", rom: "a", orient: "Kanan (Vertikal)", layoutType: .right, group: .basic),
        VowelOption(glyph: "ㅑ", rom: "ya", orient: "Kanan (Vertikal)", layoutType: .right, group: .basic),
        VowelOption(glyph: "ㅓ", rom: "eo", orient: "Kanan (Vertikal)", layoutType: .right, group: .basic),
        VowelOption(glyph: "ㅕ", rom: "yeo", orient: "Kanan (Vertikal)", layoutType: .right, group: .basic),
        VowelOption(glyph: "ㅗ", rom: "o", orient: "Bawah (Horizontal)", layoutType: .bottom, group: .basic),
        VowelOption(glyph: "ㅛ", rom: "yo", orient: "Bawah (Horizontal)", layoutType: .bottom, group: .basic),
        VowelOption(glyph: "ㅜ", rom: "u", orient: "Bawah (Horizontal)", layoutType: .bottom, group: .basic),
        VowelOption(glyph: "ㅠ", rom: "yu", orient: "Bawah (Horizontal)", layoutType: .bottom, group: .basic),
        VowelOption(glyph: "ㅡ", rom: "eu", orient: "Bawah (Horizontal)", layoutType: .bottom, group: .basic),
        VowelOption(glyph: "ㅣ", rom: "i", orient: "Kanan (Vertikal)", layoutType: .right, group: .basic),
        VowelOption(glyph: "ㅐ", rom: "ae", orient: "Kanan (Gabungan)", layoutType: .right, group: .compound),
        VowelOption(glyph: "ㅒ", rom: "yae", orient: "Kanan (Gabungan)", layoutType: .right, group: .compound),
        VowelOption(glyph: "ㅔ", rom: "e", orient: "Kanan (Gabungan)", layoutType: .right, group: .compound),
        VowelOption(glyph: "ㅖ", rom: "ye", orient: "Kanan (Gabungan)", layoutType: .right, group: .compound),
        VowelOption(glyph: "ㅘ", rom: "wa", orient: "Bawah + Kanan", layoutType: .compound, group: .compound),
        VowelOption(glyph: "ㅙ", rom: "wae", orient: "Bawah + Kanan", layoutType: .compound, group: .compound),
        VowelOption(glyph: "ㅚ", rom: "oe", orient: "Bawah + Kanan", layoutType: .compound, group: .compound),
        VowelOption(glyph: "ㅝ", rom: "wo", orient: "Bawah + Kanan", layoutType: .compound, group: .compound),
        VowelOption(glyph: "ㅞ", rom: "we", orient: "Bawah + Kanan", layoutType: .compound, group: .compound),
        VowelOption(glyph: "ㅟ", rom: "wi", orient: "Bawah + Kanan", layoutType: .compound, group: .compound),
        VowelOption(glyph: "ㅢ", rom: "ui", orient: "Bawah + Kanan", layoutType: .compound, group: .compound)
    ]

    // Complete 28 batchim slots (Empty + 27 modern final consonants)
    static let batchims: [BatchimOption] = [
        BatchimOption(glyph: "", label: "Kosong", rom: "", sound: "Suku terbuka (C+V)", group: .common),
        BatchimOption(glyph: "ㄱ", label: "ㄱ", rom: "k", sound: "Bunyi penutup -k tertahan", group: .common),
        BatchimOption(glyph: "ㄴ", label: "ㄴ", rom: "n", sound: "Bunyi penutup -n", group: .common),
        BatchimOption(glyph: "ㄷ", label: "ㄷ", rom: "t", sound: "Bunyi penutup -t tertahan", group: .common),
        BatchimOption(glyph: "ㄹ", label: "ㄹ", rom: "l", sound: "Bunyi penutup -l (lidah naik)", group: .common),
        BatchimOption(glyph: "ㅁ", label: "ㅁ", rom: "m", sound: "Bunyi penutup -m", group: .common),
        BatchimOption(glyph: "ㅂ", label: "ㅂ", rom: "p", sound: "Bunyi penutup -p tertahan", group: .common),
        BatchimOption(glyph: "ㅇ", label: "ㅇ", rom: "ng", sound: "Bunyi penutup -ng sengau", group: .common),
        BatchimOption(glyph: "ㅅ", label: "ㅅ", rom: "t", sound: "Penutup -t tertahan (seperti ㄷ)", group: .otherSingle),
        BatchimOption(glyph: "ㅈ", label: "ㅈ", rom: "t", sound: "Penutup -t tertahan (seperti ㄷ)", group: .otherSingle),
        BatchimOption(glyph: "ㅊ", label: "ㅊ", rom: "t", sound: "Penutup -t tertahan (seperti ㄷ)", group: .otherSingle),
        BatchimOption(glyph: "ㅋ", label: "ㅋ", rom: "k", sound: "Penutup -k tertahan (seperti ㄱ)", group: .otherSingle),
        BatchimOption(glyph: "ㅌ", label: "ㅌ", rom: "t", sound: "Penutup -t tertahan (seperti ㄷ)", group: .otherSingle),
        BatchimOption(glyph: "ㅍ", label: "ㅍ", rom: "p", sound: "Penutup -p tertahan (seperti ㅂ)", group: .otherSingle),
        BatchimOption(glyph: "ㅎ", label: "ㅎ", rom: "t", sound: "Penutup -t / aspirasi konsonan berikut", group: .otherSingle),
        BatchimOption(glyph: "ㄲ", label: "ㄲ", rom: "k", sound: "Penutup -k tertahan (seperti ㄱ)", group: .otherSingle),
        BatchimOption(glyph: "ㅆ", label: "ㅆ", rom: "t", sound: "Penutup -t tertahan (seperti ㄷ)", group: .otherSingle),
        BatchimOption(glyph: "ㄳ", label: "ㄳ", rom: "k", sound: "Rangkap: diucapkan -k (ㄱ)", group: .double),
        BatchimOption(glyph: "ㄵ", label: "ㄵ", rom: "n", sound: "Rangkap: diucapkan -n (ㄴ)", group: .double),
        BatchimOption(glyph: "ㄶ", label: "ㄶ", rom: "n", sound: "Rangkap: diucapkan -n (ㄴ)", group: .double),
        BatchimOption(glyph: "ㄺ", label: "ㄺ", rom: "k", sound: "Rangkap: umumnya diucapkan -k (ㄱ)", group: .double),
        BatchimOption(glyph: "ㄻ", label: "ㄻ", rom: "m", sound: "Rangkap: diucapkan -m (ㅁ)", group: .double),
        BatchimOption(glyph: "ㄼ", label: "ㄼ", rom: "l", sound: "Rangkap: umumnya diucapkan -l (ㄹ)", group: .double),
        BatchimOption(glyph: "ㄽ", label: "ㄽ", rom: "l", sound: "Rangkap: diucapkan -l (ㄹ)", group: .double),
        BatchimOption(glyph: "ㄾ", label: "ㄾ", rom: "l", sound: "Rangkap: diucapkan -l (ㄹ)", group: .double),
        BatchimOption(glyph: "ㄿ", label: "ㄿ", rom: "p", sound: "Rangkap: diucapkan -p (ㅂ)", group: .double),
        BatchimOption(glyph: "ㅀ", label: "ㅀ", rom: "l", sound: "Rangkap: diucapkan -l (ㄹ)", group: .double),
        BatchimOption(glyph: "ㅄ", label: "ㅄ", rom: "p", sound: "Rangkap: diucapkan -p (ㅂ)", group: .double)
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
