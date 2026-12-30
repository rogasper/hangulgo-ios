import Foundation

struct SpecCoverageReport: Equatable, Sendable {
    let totalTokens: Int
    let knownTokens: [String]
    let unknownTokens: [String]
    let coveragePct: Int
}

/// Offline helper for analyzing Korean technical spec text against known Glossary terms
/// and auto-generating Hangul batchim breakdowns for custom entries.
enum HangulSpecAnalyzer: Sendable {
    private static let trailingParticles: Set<Character> = [
        "은", "는", "이", "가", "을", "를", "에", "의", "로", "시", "함", "됨", "후"
    ]

    static func extractHangulTokens(from text: String) -> [String] {
        var result: [String] = []
        var seen: Set<String> = []
        var buffer = ""

        func flush() {
            guard !buffer.isEmpty else { return }
            if !seen.contains(buffer) {
                seen.insert(buffer)
                result.append(buffer)
            }
            buffer.removeAll(keepingCapacity: true)
        }

        for char in text {
            if isHangulSyllable(char) {
                buffer.append(char)
            } else {
                flush()
            }
        }
        flush()
        return result
    }

    static func normalizeToken(_ token: String) -> String {
        var current = token
        while current.count >= 2, let last = current.last, trailingParticles.contains(last) {
            current.removeLast()
        }
        return current
    }

    static func analyzeCoverage(text: String, knownHangulWords: Set<String>) -> SpecCoverageReport {
        let tokens = extractHangulTokens(from: text)
        guard !tokens.isEmpty else {
            return SpecCoverageReport(totalTokens: 0, knownTokens: [], unknownTokens: [], coveragePct: 0)
        }

        var known: [String] = []
        var unknown: [String] = []

        for token in tokens {
            let normalized = normalizeToken(token)
            let isExact = knownHangulWords.contains(token) || knownHangulWords.contains(normalized)
            let hasKnownPrefix = knownHangulWords.contains { word in
                word.count >= 2 && (token.hasPrefix(word) || normalized.hasPrefix(word))
            }

            if isExact || hasKnownPrefix {
                known.append(token)
            } else {
                unknown.append(token)
            }
        }

        let pct = Int((Double(known.count) / Double(tokens.count) * 100.0).rounded())
        return SpecCoverageReport(
            totalTokens: tokens.count,
            knownTokens: known,
            unknownTokens: unknown,
            coveragePct: min(100, max(0, pct))
        )
    }

    static func autoBatchimBreakdown(for hangul: String) -> String {
        let parts: [String] = hangul.compactMap { char in
            guard let decomposed = HangulEngine.decomposeSyllable(char) else { return nil }
            if decomposed.batchim.isEmpty {
                return "\(char) (tanpa batchim)"
            }
            return "\(char) (batchim \(decomposed.batchim))"
        }
        return parts.isEmpty ? "Masukkan suku kata Hangul untuk analisis batchim" : parts.joined(separator: " + ")
    }

    private static func isHangulSyllable(_ char: Character) -> Bool {
        guard let scalar = char.unicodeScalars.first, char.unicodeScalars.count == 1 else {
            return false
        }
        return scalar.value >= 0xAC00 && scalar.value <= 0xD7A3
    }
}
