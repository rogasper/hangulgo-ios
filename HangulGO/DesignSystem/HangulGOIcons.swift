import SwiftUI

enum HangulGOIconKind: String, CaseIterable, Sendable {
    case home
    case blocks
    case bookCode
    case userChart
    case bolt
    case flame
    case speaker
    case waveform
    case search
    case check
    case close
    case arrowRight
    case backspace
    case eyeOff
    case eye
    case turtle
    case sparkles
    case snowflake
    case lightbulb
    case layers

    var usesSolidFill: Bool {
        self == .bolt || self == .flame
    }
}

/// Translates the 24x24 2px-stroke neo-brutalist SVG icons into scaled SwiftUI Paths.
struct HangulGOIconShape: Shape, Sendable {
    let kind: HangulGOIconKind

    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 24.0
        let sy = rect.height / 24.0

        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        func addLine(_ p: inout Path, _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
            p.move(to: pt(x1, y1))
            p.addLine(to: pt(x2, y2))
        }

        var path = Path()

        switch kind {
        case .home:
            path.move(to: pt(3, 10.5))
            path.addLine(to: pt(12, 3))
            path.addLine(to: pt(21, 10.5))
            path.addLine(to: pt(21, 20))
            path.addQuadCurve(to: pt(20, 21), control: pt(21, 21))
            path.addLine(to: pt(14.5, 21))
            path.addLine(to: pt(14.5, 14.5))
            path.addLine(to: pt(9.5, 14.5))
            path.addLine(to: pt(9.5, 21))
            path.addLine(to: pt(4, 21))
            path.addQuadCurve(to: pt(3, 20), control: pt(3, 21))
            path.closeSubpath()

        case .blocks:
            path.addRoundedRect(
                in: CGRect(x: rect.minX + 3 * sx, y: rect.minY + 3 * sy, width: 7.5 * sx, height: 7.5 * sy),
                cornerSize: CGSize(width: 2 * sx, height: 2 * sy)
            )
            path.addRoundedRect(
                in: CGRect(x: rect.minX + 13.5 * sx, y: rect.minY + 3 * sy, width: 7.5 * sx, height: 7.5 * sy),
                cornerSize: CGSize(width: 2 * sx, height: 2 * sy)
            )
            path.addRoundedRect(
                in: CGRect(x: rect.minX + 3 * sx, y: rect.minY + 13.5 * sy, width: 18 * sx, height: 7.5 * sy),
                cornerSize: CGSize(width: 2 * sx, height: 2 * sy)
            )

        case .bookCode:
            path.move(to: pt(4, 5.5))
            path.addQuadCurve(to: pt(6.5, 3), control: pt(4, 3))
            path.addLine(to: pt(20, 3))
            path.addLine(to: pt(20, 19))
            path.addLine(to: pt(6.5, 19))
            path.addQuadCurve(to: pt(4, 21.5), control: pt(4, 19))
            path.closeSubpath()

            path.move(to: pt(4, 19.5))
            path.addQuadCurve(to: pt(6.5, 17), control: pt(4, 17))
            path.addLine(to: pt(20, 17))

            path.move(to: pt(10, 8))
            path.addLine(to: pt(8, 10))
            path.addLine(to: pt(10, 12))

            path.move(to: pt(14, 8))
            path.addLine(to: pt(16, 10))
            path.addLine(to: pt(14, 12))

        case .userChart:
            path.addEllipse(in: CGRect(x: rect.minX + 8.5 * sx, y: rect.minY + 4.5 * sy, width: 7 * sx, height: 7 * sy))
            path.move(to: pt(5, 19.5))
            path.addCurve(to: pt(19, 19.5), control1: pt(7, 15.2), control2: pt(17, 15.2))
            addLine(&path, 18.5, 4.5, 18.5, 7.5)
            addLine(&path, 17, 6, 20, 6)

        case .bolt:
            path.move(to: pt(13, 2))
            path.addLine(to: pt(4.5, 13.5))
            path.addLine(to: pt(11, 13.5))
            path.addLine(to: pt(10, 22))
            path.addLine(to: pt(19.5, 10.5))
            path.addLine(to: pt(13, 10.5))
            path.closeSubpath()

        case .flame:
            path.move(to: pt(12.5, 2.5))
            path.addCurve(to: pt(7, 15), control1: pt(13.2, 7), control2: pt(7, 10.5))
            path.addCurve(to: pt(18, 15), control1: pt(7, 21.5), control2: pt(18, 21.5))
            path.addCurve(to: pt(13.9, 6.8), control1: pt(18, 11.3), control2: pt(15.4, 8.8))
            path.addCurve(to: pt(11.5, 9.1), control1: pt(13.4, 8.3), control2: pt(12.3, 9.1))
            path.addCurve(to: pt(12.5, 2.5), control1: pt(12.0, 7.0), control2: pt(12.9, 4.9))
            path.closeSubpath()

        case .speaker:
            path.move(to: pt(11, 5))
            path.addLine(to: pt(6, 9))
            path.addLine(to: pt(3, 9))
            path.addLine(to: pt(3, 15))
            path.addLine(to: pt(6, 15))
            path.addLine(to: pt(11, 19))
            path.closeSubpath()

            path.move(to: pt(15.5, 8.5))
            path.addQuadCurve(to: pt(15.5, 15.5), control: pt(18.5, 12))
            path.move(to: pt(18.5, 5.5))
            path.addQuadCurve(to: pt(18.5, 18.5), control: pt(23, 12))

        case .waveform:
            addLine(&path, 4, 9, 4, 15)
            addLine(&path, 8, 5, 8, 19)
            addLine(&path, 12, 3, 12, 21)
            addLine(&path, 16, 6, 16, 18)
            addLine(&path, 20, 9, 20, 15)

        case .search:
            path.addEllipse(in: CGRect(x: rect.minX + 4 * sx, y: rect.minY + 4 * sy, width: 14 * sx, height: 14 * sy))
            addLine(&path, 16.5, 16.5, 20, 20)

        case .check:
            path.move(to: pt(5, 12.5))
            path.addLine(to: pt(9.5, 17))
            path.addLine(to: pt(19, 7.5))

        case .close:
            addLine(&path, 6, 6, 18, 18)
            addLine(&path, 18, 6, 6, 18)

        case .arrowRight:
            addLine(&path, 5, 12, 19, 12)
            path.move(to: pt(13, 6))
            path.addLine(to: pt(19, 12))
            path.addLine(to: pt(13, 18))

        case .backspace:
            path.move(to: pt(9, 5))
            path.addLine(to: pt(20, 5))
            path.addQuadCurve(to: pt(21, 6), control: pt(21, 5))
            path.addLine(to: pt(21, 18))
            path.addQuadCurve(to: pt(20, 19), control: pt(21, 19))
            path.addLine(to: pt(9, 19))
            path.addLine(to: pt(3, 12))
            path.closeSubpath()
            addLine(&path, 12, 9.5, 17, 14.5)
            addLine(&path, 17, 9.5, 12, 14.5)

        case .eyeOff:
            addLine(&path, 3, 3, 21, 21)
            path.move(to: pt(2.5, 12))
            path.addQuadCurve(to: pt(12, 5), control: pt(6, 5))
            path.addQuadCurve(to: pt(21.5, 12), control: pt(18, 5))
            path.move(to: pt(2.5, 12))
            path.addQuadCurve(to: pt(12, 19), control: pt(6, 19))
            path.addQuadCurve(to: pt(21.5, 12), control: pt(18, 19))
            path.addEllipse(in: CGRect(x: rect.minX + 9.5 * sx, y: rect.minY + 9.5 * sy, width: 5 * sx, height: 5 * sy))

        case .eye:
            path.move(to: pt(2.5, 12))
            path.addQuadCurve(to: pt(12, 5), control: pt(6, 5))
            path.addQuadCurve(to: pt(21.5, 12), control: pt(18, 5))
            path.addQuadCurve(to: pt(12, 19), control: pt(18, 19))
            path.addQuadCurve(to: pt(2.5, 12), control: pt(6, 19))
            path.closeSubpath()
            path.addEllipse(in: CGRect(x: rect.minX + 9 * sx, y: rect.minY + 9 * sy, width: 6 * sx, height: 6 * sy))

        case .turtle:
            path.move(to: pt(5, 14))
            path.addCurve(to: pt(19, 14), control1: pt(5, 6), control2: pt(19, 6))
            path.closeSubpath()
            path.move(to: pt(19, 13))
            path.addLine(to: pt(21.5, 13))
            path.addQuadCurve(to: pt(21.5, 16), control: pt(23.5, 14.5))
            path.addLine(to: pt(19, 16))
            addLine(&path, 7, 14, 7, 17)
            addLine(&path, 16, 14, 16, 17)
            addLine(&path, 3, 15, 5, 15)

        case .sparkles:
            path.move(to: pt(12, 3))
            path.addLine(to: pt(13.8, 7.8))
            path.addLine(to: pt(18.5, 9.5))
            path.addLine(to: pt(13.8, 11.2))
            path.addLine(to: pt(12, 16))
            path.addLine(to: pt(10.2, 11.2))
            path.addLine(to: pt(5.5, 9.5))
            path.addLine(to: pt(10.2, 7.8))
            path.closeSubpath()

            path.move(to: pt(19, 16))
            path.addLine(to: pt(19.8, 18.2))
            path.addLine(to: pt(22, 19))
            path.addLine(to: pt(19.8, 19.8))
            path.addLine(to: pt(19, 22))
            path.addLine(to: pt(18.2, 19.8))
            path.addLine(to: pt(16, 19))
            path.addLine(to: pt(18.2, 18.2))
            path.closeSubpath()

        case .snowflake:
            addLine(&path, 12, 2, 12, 22)
            addLine(&path, 2, 12, 22, 12)
            addLine(&path, 4.9, 4.9, 19.1, 19.1)
            addLine(&path, 19.1, 4.9, 4.9, 19.1)

        case .lightbulb:
            addLine(&path, 9, 18, 15, 18)
            addLine(&path, 10, 21, 14, 21)
            path.move(to: pt(8.5, 14.5))
            path.addCurve(to: pt(6, 9.5), control1: pt(7, 13.3), control2: pt(6, 11.5))
            path.addCurve(to: pt(18, 9.5), control1: pt(6, 2), control2: pt(18, 2))
            path.addCurve(to: pt(15.5, 14.5), control1: pt(18, 11.5), control2: pt(17, 13.3))
            path.addLine(to: pt(14.5, 16.5))
            path.addLine(to: pt(9.5, 16.5))
            path.closeSubpath()

        case .layers:
            path.move(to: pt(12, 3))
            path.addLine(to: pt(21, 7.5))
            path.addLine(to: pt(12, 12))
            path.addLine(to: pt(3, 7.5))
            path.closeSubpath()

            path.move(to: pt(3, 12))
            path.addLine(to: pt(12, 16.5))
            path.addLine(to: pt(21, 12))

            path.move(to: pt(3, 16.5))
            path.addLine(to: pt(12, 21))
            path.addLine(to: pt(21, 16.5))
        }

        return path
    }
}

struct HangulGOIcon: View {
    let kind: HangulGOIconKind
    var size: CGFloat = 16
    var color: Color = HangulGOColor.onyx800

    private var strokeWidth: CGFloat {
        max(1.6, size * 0.11)
    }

    var body: some View {
        let shape = HangulGOIconShape(kind: kind)
        Group {
            if kind.usesSolidFill {
                shape
                    .fill(color)
                    .overlay(
                        shape.stroke(color, style: StrokeStyle(lineWidth: strokeWidth * 0.65, lineCap: .round, lineJoin: .round))
                    )
            } else {
                shape
                    .stroke(color, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

struct AnimatedWaveformIcon: View {
    var isAnimating: Bool
    var size: CGFloat = 16
    var color: Color = HangulGOColor.volt400

    private let baseHeights: [CGFloat] = [0.42, 0.78, 1.0, 0.68, 0.42]

    var body: some View {
        HStack(spacing: max(1.5, size * 0.12)) {
            ForEach(0..<5, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(color)
                    .frame(
                        width: max(1.6, size * 0.12),
                        height: size * (isAnimating ? (index.isMultiple(of: 2) ? 0.95 : 0.55) : baseHeights[index])
                    )
                    .animation(
                        isAnimating
                            ? .easeInOut(duration: 0.45).repeatForever(autoreverses: true).delay(Double(index) * 0.1)
                            : .default,
                        value: isAnimating
                    )
            }
        }
        .frame(width: size, height: size)
    }
}
