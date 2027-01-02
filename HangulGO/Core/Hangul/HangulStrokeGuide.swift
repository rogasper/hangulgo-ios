import Foundation

struct StrokePoint: Equatable, Sendable {
    let x: Double
    let y: Double
}

struct GuidedStroke: Equatable, Sendable {
    let points: [StrokePoint]
    let isCircle: Bool

    init(points: [StrokePoint], isCircle: Bool = false) {
        self.points = points
        self.isCircle = isCircle
    }
}

struct StrokeEvalResult: Equatable, Sendable {
    let scorePct: Int
    let recallPct: Int
    let precisionPct: Int
    let passed: Bool
}

/// Standard Korean stroke order guides (14 basic consonants + 10 basic vowels)
/// and offline coverage evaluator.
enum HangulStrokeGuide: Sendable {
    private static func pt(_ x: Double, _ y: Double) -> StrokePoint {
        StrokePoint(x: x, y: y)
    }

    private static let guides: [String: [GuidedStroke]] = [
        // 14 Basic Consonants
        "ㄱ": [GuidedStroke(points: [pt(0.28, 0.30), pt(0.72, 0.30), pt(0.72, 0.74)])],
        "ㄴ": [GuidedStroke(points: [pt(0.30, 0.28), pt(0.30, 0.72), pt(0.74, 0.72)])],
        "ㄷ": [
            GuidedStroke(points: [pt(0.28, 0.28), pt(0.72, 0.28)]),
            GuidedStroke(points: [pt(0.30, 0.28), pt(0.30, 0.72), pt(0.74, 0.72)])
        ],
        "ㄹ": [
            GuidedStroke(points: [pt(0.28, 0.26), pt(0.72, 0.26), pt(0.72, 0.49)]),
            GuidedStroke(points: [pt(0.28, 0.50), pt(0.72, 0.50)]),
            GuidedStroke(points: [pt(0.30, 0.50), pt(0.30, 0.74), pt(0.74, 0.74)])
        ],
        "ㅁ": [
            GuidedStroke(points: [pt(0.30, 0.28), pt(0.30, 0.72)]),
            GuidedStroke(points: [pt(0.30, 0.28), pt(0.72, 0.28), pt(0.72, 0.72)]),
            GuidedStroke(points: [pt(0.30, 0.72), pt(0.72, 0.72)])
        ],
        "ㅂ": [
            GuidedStroke(points: [pt(0.30, 0.24), pt(0.30, 0.76)]),
            GuidedStroke(points: [pt(0.70, 0.24), pt(0.70, 0.76)]),
            GuidedStroke(points: [pt(0.30, 0.50), pt(0.70, 0.50)]),
            GuidedStroke(points: [pt(0.30, 0.74), pt(0.70, 0.74)])
        ],
        "ㅅ": [
            GuidedStroke(points: [pt(0.50, 0.24), pt(0.45, 0.52), pt(0.26, 0.76)]),
            GuidedStroke(points: [pt(0.50, 0.46), pt(0.74, 0.76)])
        ],
        "ㅇ": [
            GuidedStroke(points: [pt(0.50, 0.26), pt(0.28, 0.50), pt(0.50, 0.74), pt(0.72, 0.50)], isCircle: true)
        ],
        "ㅈ": [
            GuidedStroke(points: [pt(0.26, 0.30), pt(0.74, 0.30)]),
            GuidedStroke(points: [pt(0.50, 0.30), pt(0.45, 0.54), pt(0.26, 0.76)]),
            GuidedStroke(points: [pt(0.50, 0.48), pt(0.74, 0.76)])
        ],
        "ㅊ": [
            GuidedStroke(points: [pt(0.42, 0.22), pt(0.58, 0.22)]),
            GuidedStroke(points: [pt(0.26, 0.34), pt(0.74, 0.34)]),
            GuidedStroke(points: [pt(0.50, 0.34), pt(0.45, 0.56), pt(0.26, 0.78)]),
            GuidedStroke(points: [pt(0.50, 0.52), pt(0.74, 0.78)])
        ],
        "ㅋ": [
            GuidedStroke(points: [pt(0.28, 0.28), pt(0.72, 0.28), pt(0.72, 0.74)]),
            GuidedStroke(points: [pt(0.30, 0.50), pt(0.70, 0.50)])
        ],
        "ㅌ": [
            GuidedStroke(points: [pt(0.28, 0.26), pt(0.72, 0.26)]),
            GuidedStroke(points: [pt(0.30, 0.50), pt(0.68, 0.50)]),
            GuidedStroke(points: [pt(0.30, 0.26), pt(0.30, 0.74), pt(0.74, 0.74)])
        ],
        "ㅍ": [
            GuidedStroke(points: [pt(0.26, 0.28), pt(0.74, 0.28)]),
            GuidedStroke(points: [pt(0.38, 0.28), pt(0.38, 0.72)]),
            GuidedStroke(points: [pt(0.62, 0.28), pt(0.62, 0.72)]),
            GuidedStroke(points: [pt(0.26, 0.72), pt(0.74, 0.72)])
        ],
        "ㅎ": [
            GuidedStroke(points: [pt(0.42, 0.20), pt(0.58, 0.20)]),
            GuidedStroke(points: [pt(0.24, 0.34), pt(0.76, 0.34)]),
            GuidedStroke(points: [pt(0.50, 0.44), pt(0.32, 0.61), pt(0.50, 0.78), pt(0.68, 0.61)], isCircle: true)
        ],

        // 10 Basic Vowels
        "ㅏ": [
            GuidedStroke(points: [pt(0.44, 0.22), pt(0.44, 0.78)]),
            GuidedStroke(points: [pt(0.44, 0.50), pt(0.70, 0.50)])
        ],
        "ㅑ": [
            GuidedStroke(points: [pt(0.44, 0.22), pt(0.44, 0.78)]),
            GuidedStroke(points: [pt(0.44, 0.40), pt(0.70, 0.40)]),
            GuidedStroke(points: [pt(0.44, 0.60), pt(0.70, 0.60)])
        ],
        "ㅓ": [
            GuidedStroke(points: [pt(0.30, 0.50), pt(0.56, 0.50)]),
            GuidedStroke(points: [pt(0.56, 0.22), pt(0.56, 0.78)])
        ],
        "ㅕ": [
            GuidedStroke(points: [pt(0.30, 0.40), pt(0.56, 0.40)]),
            GuidedStroke(points: [pt(0.30, 0.60), pt(0.56, 0.60)]),
            GuidedStroke(points: [pt(0.56, 0.22), pt(0.56, 0.78)])
        ],
        "ㅗ": [
            GuidedStroke(points: [pt(0.50, 0.30), pt(0.50, 0.58)]),
            GuidedStroke(points: [pt(0.22, 0.58), pt(0.78, 0.58)])
        ],
        "ㅛ": [
            GuidedStroke(points: [pt(0.40, 0.30), pt(0.40, 0.58)]),
            GuidedStroke(points: [pt(0.60, 0.30), pt(0.60, 0.58)]),
            GuidedStroke(points: [pt(0.22, 0.58), pt(0.78, 0.58)])
        ],
        "ㅜ": [
            GuidedStroke(points: [pt(0.22, 0.42), pt(0.78, 0.42)]),
            GuidedStroke(points: [pt(0.50, 0.42), pt(0.50, 0.72)])
        ],
        "ㅠ": [
            GuidedStroke(points: [pt(0.22, 0.42), pt(0.78, 0.42)]),
            GuidedStroke(points: [pt(0.40, 0.42), pt(0.40, 0.72)]),
            GuidedStroke(points: [pt(0.60, 0.42), pt(0.60, 0.72)])
        ],
        "ㅡ": [GuidedStroke(points: [pt(0.22, 0.50), pt(0.78, 0.50)])],
        "ㅣ": [GuidedStroke(points: [pt(0.50, 0.22), pt(0.50, 0.78)])]
    ]

    static func strokes(for glyph: String) -> [GuidedStroke] {
        guides[glyph] ?? []
    }

    static func evaluateStrokeCoverage(
        templateCore: [Bool],
        templateTolerance: [Bool],
        userInk: [Bool]
    ) -> StrokeEvalResult {
        guard templateCore.count == userInk.count, templateTolerance.count == userInk.count else {
            return StrokeEvalResult(scorePct: 0, recallPct: 0, precisionPct: 0, passed: false)
        }

        var templatePixels = 0
        var coveredTemplatePixels = 0
        var userPixels = 0
        var onTargetUserPixels = 0

        for i in 0..<templateCore.count {
            if templateCore[i] {
                templatePixels += 1
                if userInk[i] { coveredTemplatePixels += 1 }
            }
            if userInk[i] {
                userPixels += 1
                if templateTolerance[i] { onTargetUserPixels += 1 }
            }
        }

        guard templatePixels > 0, userPixels > 0 else {
            return StrokeEvalResult(scorePct: 0, recallPct: 0, precisionPct: 0, passed: false)
        }

        let recall = Double(coveredTemplatePixels) / Double(templatePixels)
        let precision = Double(onTargetUserPixels) / Double(userPixels)
        let combined = min(1.0, max(0.0, 0.65 * recall + 0.35 * precision))

        let scorePct = Int((combined * 100.0).rounded())
        let recallPct = Int((recall * 100.0).rounded())
        let precisionPct = Int((precision * 100.0).rounded())
        let passed = scorePct >= 60 && recall >= 0.45 && precision >= 0.35

        return StrokeEvalResult(
            scorePct: scorePct,
            recallPct: recallPct,
            precisionPct: precisionPct,
            passed: passed
        )
    }
}
