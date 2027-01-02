import SwiftUI
import UIKit

enum HangulStrokeEvaluator {
    private static let gridSize = 96

    static func evaluate(
        glyph: String,
        strokes: [[CGPoint]],
        canvasSize: CGFloat
    ) -> StrokeEvalResult {
        guard !glyph.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !strokes.isEmpty,
              canvasSize > 0 else {
            return StrokeEvalResult(scorePct: 0, recallPct: 0, precisionPct: 0, passed: false)
        }

        let coreMask = renderGlyphMask(glyph: glyph, strokeExtraWidth: 0)
        let toleranceMask = renderGlyphMask(glyph: glyph, strokeExtraWidth: 10)
        let userMask = renderUserStrokesMask(strokes: strokes, canvasSize: canvasSize)

        return HangulStrokeGuide.evaluateStrokeCoverage(
            templateCore: coreMask,
            templateTolerance: toleranceMask,
            userInk: userMask
        )
    }

    private static func renderGlyphMask(glyph: String, strokeExtraWidth: CGFloat) -> [Bool] {
        let size = CGSize(width: gridSize, height: gridSize)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false

        let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            let font = UIFont.boldSystemFont(ofSize: CGFloat(gridSize) * 0.62)
            var attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor.black
            ]
            if strokeExtraWidth > 0 {
                attrs[.strokeColor] = UIColor.black
                attrs[.strokeWidth] = -strokeExtraWidth
            }
            let attrStr = NSAttributedString(string: glyph, attributes: attrs)
            let textSize = attrStr.size()
            let drawRect = CGRect(
                x: (size.width - textSize.width) / 2.0,
                y: (size.height - textSize.height) / 2.0,
                width: textSize.width,
                height: textSize.height
            )
            attrStr.draw(in: drawRect)
        }
        return extractAlphaMask(from: image)
    }

    private static func renderUserStrokesMask(strokes: [[CGPoint]], canvasSize: CGFloat) -> [Bool] {
        let size = CGSize(width: gridSize, height: gridSize)
        let scale = CGFloat(gridSize) / canvasSize
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false

        let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            let cg = ctx.cgContext
            cg.setStrokeColor(UIColor.black.cgColor)
            cg.setFillColor(UIColor.black.cgColor)
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            cg.setLineWidth(10)

            for stroke in strokes {
                if stroke.count == 1, let p = stroke.first {
                    let r: CGFloat = 5
                    cg.fillEllipse(in: CGRect(x: p.x * scale - r, y: p.y * scale - r, width: r * 2, height: r * 2))
                } else if stroke.count > 1 {
                    cg.beginPath()
                    cg.move(to: CGPoint(x: stroke[0].x * scale, y: stroke[0].y * scale))
                    for i in 1..<stroke.count {
                        cg.addLine(to: CGPoint(x: stroke[i].x * scale, y: stroke[i].y * scale))
                    }
                    cg.strokePath()
                }
            }
        }
        return extractAlphaMask(from: image)
    }

    private static func extractAlphaMask(from image: UIImage) -> [Bool] {
        let count = gridSize * gridSize
        guard let cgImage = image.cgImage else { return Array(repeating: false, count: count) }
        var bytes = [UInt8](repeating: 0, count: count)
        guard let ctx = CGContext(
            data: &bytes,
            width: gridSize,
            height: gridSize,
            bitsPerComponent: 8,
            bytesPerRow: gridSize,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue
        ) else {
            return Array(repeating: false, count: count)
        }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: gridSize, height: gridSize))
        return bytes.map { $0 > 40 }
    }
}

struct HangulDrawingCanvasView: View {
    let glyph: String
    let strokes: [[CGPoint]]
    let guidedStrokes: [GuidedStroke]
    let showGuide: Bool
    let showStrokeOrder: Bool
    let onAddStroke: ([CGPoint]) -> Void
    var canvasSize: CGFloat = 236

    @State private var activeStroke: [CGPoint] = []

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(HangulGOColor.paper100)

            // Ghost template (Level 1 tracing guide)
            if showGuide {
                Text(glyph)
                    .font(.system(size: 136, weight: .bold))
                    .foregroundStyle(HangulGOColor.onyx800.opacity(0.09))
                    .allowsHitTesting(false)
            }

            // Grid + Guided Stroke Order (Level 2) + User Ink
            Canvas { context, size in
                let w = size.width
                let h = size.height

                // 4-quadrant dashed practice grid
                var gridPath = Path()
                gridPath.move(to: CGPoint(x: w / 2, y: 12))
                gridPath.addLine(to: CGPoint(x: w / 2, y: h - 12))
                gridPath.move(to: CGPoint(x: 12, y: h / 2))
                gridPath.addLine(to: CGPoint(x: w - 12, y: h / 2))
                context.stroke(
                    gridPath,
                    with: .color(HangulGOColor.slate200),
                    style: StrokeStyle(lineWidth: 1, dash: [6, 6])
                )

                // Level 2: Guided stroke order arrows + step badges
                if showStrokeOrder && !guidedStrokes.isEmpty {
                    let activeStepIdx = strokes.count
                    for (idx, guided) in guidedStrokes.enumerated() where guided.points.count >= 2 {
                        let isCurrent = idx == activeStepIdx
                        let isDone = idx < activeStepIdx
                        let guideColor: Color = isCurrent
                            ? HangulGOColor.popViolet
                            : (isDone ? HangulGOColor.slate400.opacity(0.35) : HangulGOColor.slate400.opacity(0.65))

                        let pts = guided.points.map { CGPoint(x: $0.x * w, y: $0.y * h) }
                        if guided.isCircle, pts.count >= 4 {
                            let center = CGPoint(x: (pts[1].x + pts[3].x) / 2, y: (pts[0].y + pts[2].y) / 2)
                            let radius = (pts[3].x - pts[1].x) / 2
                            let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                            context.stroke(
                                Path(ellipseIn: rect),
                                with: .color(guideColor),
                                style: StrokeStyle(lineWidth: isCurrent ? 2.5 : 1.5, dash: [5, 4])
                            )
                        } else {
                            var path = Path()
                            path.move(to: pts[0])
                            for i in 1..<pts.count {
                                path.addLine(to: pts[i])
                            }
                            context.stroke(
                                path,
                                with: .color(guideColor),
                                style: StrokeStyle(lineWidth: isCurrent ? 2.5 : 1.5, lineCap: .round, lineJoin: .round, dash: [5, 4])
                            )

                            let prev = pts[pts.count - 2]
                            let end = pts[pts.count - 1]
                            if hypot(end.x - prev.x, end.y - prev.y) > 6 {
                                let angle = atan2(end.y - prev.y, end.x - prev.x)
                                let arrowLen: CGFloat = 8
                                var arrow = Path()
                                arrow.move(to: end)
                                arrow.addLine(to: CGPoint(x: end.x - arrowLen * cos(angle - 0.55), y: end.y - arrowLen * sin(angle - 0.55)))
                                arrow.move(to: end)
                                arrow.addLine(to: CGPoint(x: end.x - arrowLen * cos(angle + 0.55), y: end.y - arrowLen * sin(angle + 0.55)))
                                context.stroke(arrow, with: .color(guideColor), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            }
                        }

                        // Step number badge
                        let startPt = pts[0]
                        let r: CGFloat = 9
                        let badgeRect = CGRect(x: startPt.x - r, y: startPt.y - r, width: r * 2, height: r * 2)
                        context.fill(Path(ellipseIn: badgeRect), with: .color(isCurrent ? HangulGOColor.popViolet : .white))
                        context.stroke(Path(ellipseIn: badgeRect), with: .color(guideColor), lineWidth: 1.2)
                        let label = Text("\(idx + 1)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(isCurrent ? Color.white : HangulGOColor.onyx800)
                        context.draw(label, at: startPt, anchor: .center)
                    }
                }

                // Completed + active user strokes
                let inkStyle = StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round)
                func drawInk(_ pts: [CGPoint]) {
                    if pts.count == 1, let p = pts.first {
                        let r: CGFloat = 5
                        context.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)), with: .color(HangulGOColor.onyx800))
                    } else if pts.count > 1 {
                        var path = Path()
                        path.move(to: pts[0])
                        for i in 1..<pts.count {
                            path.addLine(to: pts[i])
                        }
                        context.stroke(path, with: .color(HangulGOColor.onyx800), style: inkStyle)
                    }
                }

                for stroke in strokes {
                    drawInk(stroke)
                }
                if !activeStroke.isEmpty {
                    drawInk(activeStroke)
                }
            }
            .allowsHitTesting(false)
        }
        .frame(width: canvasSize, height: canvasSize)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(HangulGOColor.slate200, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .local)
                .onChanged { value in
                    let pt = CGPoint(
                        x: min(max(0, value.location.x), canvasSize),
                        y: min(max(0, value.location.y), canvasSize)
                    )
                    activeStroke.append(pt)
                }
                .onEnded { _ in
                    if !activeStroke.isEmpty {
                        onAddStroke(activeStroke)
                    }
                    activeStroke = []
                }
        )
    }
}
