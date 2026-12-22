import SwiftUI

/// Original HangulGO Brand Mascot 1:
/// Friendly Hangul Syllable Block Robot with signal antenna, terminal visor, and FinTech Won (₩) emblem.
struct MascotSyllableBotView: View {
    var size: CGFloat = 64

    var body: some View {
        let s = size / 120.0
        let stroke = max(1.8, 3.6 * s)

        ZStack {
            // Side ear nubs (PopSky)
            HStack(spacing: 74 * s) {
                RoundedRectangle(cornerRadius: 5 * s, style: .continuous)
                    .fill(HangulGOColor.popSky)
                    .frame(width: 11 * s, height: 22 * s)
                    .overlay(RoundedRectangle(cornerRadius: 5 * s, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.9))
                RoundedRectangle(cornerRadius: 5 * s, style: .continuous)
                    .fill(HangulGOColor.popSky)
                    .frame(width: 11 * s, height: 22 * s)
                    .overlay(RoundedRectangle(cornerRadius: 5 * s, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.9))
            }
            .offset(y: 6 * s)

            // Geometric signal antenna
            VStack(spacing: 0) {
                Circle()
                    .fill(HangulGOColor.volt500)
                    .frame(width: 15 * s, height: 15 * s)
                    .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.9))
                Rectangle()
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 4 * s, height: 12 * s)
            }
            .offset(y: -44 * s)

            // Main rounded syllable-block chassis (PopViolet gradient)
            RoundedRectangle(cornerRadius: 24 * s, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xB89EFF), HangulGOColor.popViolet],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 78 * s, height: 74 * s)
                .overlay(
                    RoundedRectangle(cornerRadius: 24 * s, style: .continuous)
                        .stroke(HangulGOColor.onyx800, lineWidth: stroke)
                )
                .offset(y: 6 * s)

            // Dark terminal visor face
            RoundedRectangle(cornerRadius: 14 * s, style: .continuous)
                .fill(HangulGOColor.onyx800)
                .frame(width: 58 * s, height: 34 * s)
                .overlay(
                    VStack(spacing: 4 * s) {
                        HStack(spacing: 14 * s) {
                            RoundedRectangle(cornerRadius: 3 * s)
                                .fill(HangulGOColor.volt400)
                                .frame(width: 9 * s, height: 11 * s)
                            RoundedRectangle(cornerRadius: 3 * s)
                                .fill(HangulGOColor.volt400)
                                .frame(width: 9 * s, height: 11 * s)
                        }
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: 0))
                            p.addQuadCurve(
                                to: CGPoint(x: 16 * s, y: 0),
                                control: CGPoint(x: 8 * s, y: 6 * s)
                            )
                        }
                        .stroke(HangulGOColor.volt400, style: StrokeStyle(lineWidth: max(1.4, 2.6 * s), lineCap: .round))
                        .frame(width: 16 * s, height: 6 * s)
                    }
                )
                .offset(y: -2 * s)

            // Bottom FinTech Won (₩) emblem pill
            Text("₩")
                .font(.system(size: 13 * s, weight: .black))
                .foregroundStyle(HangulGOColor.onyx800)
                .frame(width: 26 * s, height: 20 * s)
                .background(HangulGOColor.volt500)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: max(1.4, 2.6 * s)))
                .offset(y: 35 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Original HangulGO Brand Mascot 2:
/// Stacked Syllable + Batchim Foundation Companion (C+V tile resting on a PopCoral "받침" block).
struct MascotBatchimStackView: View {
    var size: CGFloat = 56

    var body: some View {
        let s = size / 120.0
        let stroke = max(1.8, 3.6 * s)

        ZStack {
            // Upper Volt Lime C+V syllable tile
            RoundedRectangle(cornerRadius: 18 * s, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [HangulGOColor.volt300, HangulGOColor.volt500],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 72 * s, height: 52 * s)
                .overlay(
                    RoundedRectangle(cornerRadius: 18 * s, style: .continuous)
                        .stroke(HangulGOColor.onyx800, lineWidth: stroke)
                )
                .overlay(
                    VStack(spacing: 4 * s) {
                        HStack(spacing: 16 * s) {
                            Circle()
                                .fill(HangulGOColor.onyx800)
                                .frame(width: 8 * s, height: 8 * s)
                            Circle()
                                .fill(HangulGOColor.onyx800)
                                .frame(width: 8 * s, height: 8 * s)
                        }
                        HStack(spacing: 14 * s) {
                            Circle()
                                .fill(HangulGOColor.popCoral.opacity(0.65))
                                .frame(width: 7 * s, height: 5 * s)
                            Path { p in
                                p.move(to: CGPoint(x: 0, y: 0))
                                p.addQuadCurve(
                                    to: CGPoint(x: 14 * s, y: 0),
                                    control: CGPoint(x: 7 * s, y: 6 * s)
                                )
                            }
                            .stroke(HangulGOColor.onyx800, style: StrokeStyle(lineWidth: max(1.4, 2.8 * s), lineCap: .round))
                            .frame(width: 14 * s, height: 6 * s)
                            Circle()
                                .fill(HangulGOColor.popCoral.opacity(0.65))
                                .frame(width: 7 * s, height: 5 * s)
                        }
                    }
                )
                .offset(y: -14 * s)

            // Lower PopCoral Batchim foundation block
            RoundedRectangle(cornerRadius: 14 * s, style: .continuous)
                .fill(HangulGOColor.popCoral)
                .frame(width: 78 * s, height: 34 * s)
                .overlay(
                    RoundedRectangle(cornerRadius: 14 * s, style: .continuous)
                        .stroke(HangulGOColor.onyx800, lineWidth: stroke)
                )
                .overlay(
                    Text("받침")
                        .font(.system(size: 16 * s, weight: .black))
                        .foregroundStyle(HangulGOColor.paper50)
                )
                .offset(y: 28 * s)

            // Top-right PopSky geometric spark diamond
            RoundedRectangle(cornerRadius: 3 * s)
                .fill(HangulGOColor.popSky)
                .frame(width: 14 * s, height: 14 * s)
                .overlay(RoundedRectangle(cornerRadius: 3 * s).stroke(HangulGOColor.onyx800, lineWidth: max(1.3, 2.4 * s)))
                .rotationEffect(.degrees(45))
                .offset(x: 36 * s, y: -38 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Original HangulGO Brand Mascot 3:
/// Backend Spec Microchip Companion with 8 Volt Lime pins, Onyx display, and "한글" corner badge.
struct MascotSpecChipView: View {
    var size: CGFloat = 56

    var body: some View {
        let s = size / 120.0
        let stroke = max(1.7, 3.4 * s)

        ZStack {
            // Vertical circuit pins (top & bottom)
            VStack(spacing: 68 * s) {
                HStack(spacing: 20 * s) {
                    chipPin(width: 10 * s, height: 12 * s, stroke: stroke)
                    chipPin(width: 10 * s, height: 12 * s, stroke: stroke)
                }
                HStack(spacing: 20 * s) {
                    chipPin(width: 10 * s, height: 12 * s, stroke: stroke)
                    chipPin(width: 10 * s, height: 12 * s, stroke: stroke)
                }
            }

            // Horizontal circuit pins (left & right)
            HStack(spacing: 68 * s) {
                VStack(spacing: 20 * s) {
                    chipPin(width: 12 * s, height: 10 * s, stroke: stroke)
                    chipPin(width: 12 * s, height: 10 * s, stroke: stroke)
                }
                VStack(spacing: 20 * s) {
                    chipPin(width: 12 * s, height: 10 * s, stroke: stroke)
                    chipPin(width: 12 * s, height: 10 * s, stroke: stroke)
                }
            }

            // Microchip chassis (PopViolet)
            RoundedRectangle(cornerRadius: 20 * s, style: .continuous)
                .fill(HangulGOColor.popViolet)
                .frame(width: 72 * s, height: 72 * s)
                .overlay(
                    RoundedRectangle(cornerRadius: 20 * s, style: .continuous)
                        .stroke(HangulGOColor.onyx800, lineWidth: stroke)
                )

            // Inner Onyx800 screen with friendly eyes & audio-wave smile
            RoundedRectangle(cornerRadius: 12 * s, style: .continuous)
                .fill(HangulGOColor.onyx800)
                .frame(width: 50 * s, height: 46 * s)
                .overlay(
                    VStack(spacing: 5 * s) {
                        HStack(spacing: 12 * s) {
                            Circle()
                                .fill(HangulGOColor.volt400)
                                .frame(width: 8 * s, height: 8 * s)
                            Circle()
                                .fill(HangulGOColor.volt400)
                                .frame(width: 8 * s, height: 8 * s)
                        }
                        HStack(spacing: 3 * s) {
                            Capsule().fill(HangulGOColor.popSky).frame(width: 3 * s, height: 6 * s)
                            Capsule().fill(HangulGOColor.volt400).frame(width: 3 * s, height: 10 * s)
                            Capsule().fill(HangulGOColor.volt400).frame(width: 3 * s, height: 7 * s)
                            Capsule().fill(HangulGOColor.popSky).frame(width: 3 * s, height: 6 * s)
                        }
                    }
                )

            // Top-right "한글" sticker pill
            Text("한글")
                .font(.system(size: 11 * s, weight: .black))
                .foregroundStyle(HangulGOColor.onyx800)
                .padding(.horizontal, 7 * s)
                .padding(.vertical, 3 * s)
                .background(HangulGOColor.volt500)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: max(1.3, 2.4 * s)))
                .rotationEffect(.degrees(8))
                .offset(x: 30 * s, y: -34 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func chipPin(width: CGFloat, height: CGFloat, stroke: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: min(width, height) * 0.35, style: .continuous)
            .fill(HangulGOColor.volt500)
            .frame(width: width, height: height)
            .overlay(
                RoundedRectangle(cornerRadius: min(width, height) * 0.35, style: .continuous)
                    .stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.85)
            )
    }
}

#Preview {
    HStack(spacing: 24) {
        MascotBatchimStackView(size: 64)
        MascotSyllableBotView(size: 72)
        MascotSpecChipView(size: 64)
    }
    .padding()
    .background(HangulGOColor.paper100)
}
