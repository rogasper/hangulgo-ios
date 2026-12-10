import SwiftUI

/// Purple clay character wearing a Volt Lime "GO!" cap and pixel sunglasses.
struct MascotCapCharView: View {
    var size: CGFloat = 64

    var body: some View {
        let s = size / 120.0
        let stroke = max(1.8, 3.5 * s)

        ZStack {
            // Legs
            HStack(spacing: 16 * s) {
                RoundedRectangle(cornerRadius: 6 * s)
                    .fill(Color(hex: 0x7C5CFF))
                    .frame(width: 12 * s, height: 14 * s)
                    .overlay(RoundedRectangle(cornerRadius: 6 * s).stroke(HangulGOColor.onyx800, lineWidth: stroke))
                RoundedRectangle(cornerRadius: 6 * s)
                    .fill(Color(hex: 0x7C5CFF))
                    .frame(width: 12 * s, height: 14 * s)
                    .overlay(RoundedRectangle(cornerRadius: 6 * s).stroke(HangulGOColor.onyx800, lineWidth: stroke))
            }
            .offset(y: 43 * s)

            // Main purple clay body
            RoundedRectangle(cornerRadius: 28 * s, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xC4B5FD), HangulGOColor.popViolet, Color(hex: 0x6D4AFF)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 68 * s, height: 60 * s)
                .overlay(
                    RoundedRectangle(cornerRadius: 28 * s, style: .continuous)
                        .stroke(HangulGOColor.onyx800, lineWidth: stroke)
                )
                .offset(y: 12 * s)

            // Volt Lime Cap dome
            UnevenRoundedRectangle(
                topLeadingRadius: 26 * s,
                bottomLeadingRadius: 4 * s,
                bottomTrailingRadius: 4 * s,
                topTrailingRadius: 26 * s
            )
            .fill(
                LinearGradient(
                    colors: [HangulGOColor.volt300, HangulGOColor.volt500],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 60 * s, height: 26 * s)
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: 26 * s,
                    bottomLeadingRadius: 4 * s,
                    bottomTrailingRadius: 4 * s,
                    topTrailingRadius: 26 * s
                )
                .stroke(HangulGOColor.onyx800, lineWidth: stroke)
            )
            .overlay(
                Text("GO!")
                    .font(.system(size: 11 * s, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .offset(y: -1 * s)
            )
            .offset(y: -26 * s)

            // Cap visor
            Capsule()
                .fill(HangulGOColor.volt500)
                .frame(width: 56 * s, height: 9 * s)
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.9))
                .rotationEffect(.degrees(4))
                .offset(x: -6 * s, y: -15 * s)

            // Pixel sunglasses
            HStack(spacing: 4 * s) {
                RoundedRectangle(cornerRadius: 3 * s)
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 22 * s, height: 14 * s)
                    .overlay(alignment: .topLeading) {
                        Rectangle()
                            .fill(HangulGOColor.volt400)
                            .frame(width: 5 * s, height: 3 * s)
                            .padding(.top, 3 * s)
                            .padding(.leading, 4 * s)
                    }
                RoundedRectangle(cornerRadius: 3 * s)
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 22 * s, height: 14 * s)
                    .overlay(alignment: .topLeading) {
                        Rectangle()
                            .fill(HangulGOColor.volt400)
                            .frame(width: 5 * s, height: 3 * s)
                            .padding(.top, 3 * s)
                            .padding(.leading, 4 * s)
                    }
            }
            .overlay(
                Rectangle()
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 10 * s, height: 4 * s)
            )
            .offset(y: 3 * s)

            // Smile
            Path { path in
                path.move(to: CGPoint(x: 52 * s, y: 78 * s))
                path.addQuadCurve(
                    to: CGPoint(x: 68 * s, y: 78 * s),
                    control: CGPoint(x: 60 * s, y: 84 * s)
                )
            }
            .stroke(HangulGOColor.onyx800, style: StrokeStyle(lineWidth: stroke * 0.9, lineCap: .round))

            // ㄱ chest badge
            Circle()
                .fill(HangulGOColor.volt500)
                .frame(width: 16 * s, height: 16 * s)
                .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: max(1.4, 2.5 * s)))
                .overlay(
                    Text("ㄱ")
                        .font(.system(size: 10 * s, weight: .black))
                        .foregroundStyle(HangulGOColor.onyx800)
                )
                .offset(y: 31 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Coral-faced flower character with Volt Lime petals and "받침!" sticker badge.
struct MascotFlowerBatchimView: View {
    var size: CGFloat = 56

    var body: some View {
        let s = size / 120.0
        let stroke = max(1.8, 3.5 * s)

        ZStack {
            // 8 petals
            ForEach(0..<8, id: \.self) { index in
                let angle = Double(index) * (.pi / 4.0)
                let radius: CGFloat = 34 * s
                Circle()
                    .fill(index.isMultiple(of: 2) ? HangulGOColor.volt500 : HangulGOColor.volt400)
                    .frame(width: 30 * s, height: 30 * s)
                    .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: stroke))
                    .offset(
                        x: CGFloat(cos(angle)) * radius,
                        y: CGFloat(sin(angle)) * radius
                    )
            }

            // Coral center face
            Circle()
                .fill(HangulGOColor.popCoral)
                .frame(width: 54 * s, height: 54 * s)
                .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: stroke))

            // Eyes
            HStack(spacing: 12 * s) {
                Circle()
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 9 * s, height: 9 * s)
                    .overlay(alignment: .topTrailing) {
                        Circle()
                            .fill(HangulGOColor.paper50)
                            .frame(width: 3 * s, height: 3 * s)
                            .padding(1.5 * s)
                    }
                Circle()
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 9 * s, height: 9 * s)
                    .overlay(alignment: .topTrailing) {
                        Circle()
                            .fill(HangulGOColor.paper50)
                            .frame(width: 3 * s, height: 3 * s)
                            .padding(1.5 * s)
                    }
            }
            .offset(y: -5 * s)

            // Smile
            Path { path in
                path.move(to: CGPoint(x: 51 * s, y: 67 * s))
                path.addQuadCurve(
                    to: CGPoint(x: 69 * s, y: 67 * s),
                    control: CGPoint(x: 60 * s, y: 74 * s)
                )
            }
            .stroke(HangulGOColor.onyx800, style: StrokeStyle(lineWidth: stroke * 0.9, lineCap: .round))

            // "받침!" badge
            Text("받침!")
                .font(.system(size: 10 * s, weight: .heavy))
                .foregroundStyle(HangulGOColor.paper50)
                .padding(.horizontal, 8 * s)
                .padding(.vertical, 3 * s)
                .background(HangulGOColor.popViolet)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: max(1.4, 2.5 * s)))
                .rotationEffect(.degrees(-10))
                .offset(x: 26 * s, y: 34 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Violet camera character with lime shutter, lens glint, and "한글" pill badge.
struct MascotCamHangulView: View {
    var size: CGFloat = 56

    var body: some View {
        let s = size / 120.0
        let stroke = max(1.8, 3.5 * s)

        ZStack {
            // Lime legs
            HStack(spacing: 16 * s) {
                RoundedRectangle(cornerRadius: 5 * s)
                    .fill(HangulGOColor.volt500)
                    .frame(width: 10 * s, height: 14 * s)
                    .overlay(RoundedRectangle(cornerRadius: 5 * s).stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.9))
                RoundedRectangle(cornerRadius: 5 * s)
                    .fill(HangulGOColor.volt500)
                    .frame(width: 10 * s, height: 14 * s)
                    .overlay(RoundedRectangle(cornerRadius: 5 * s).stroke(HangulGOColor.onyx800, lineWidth: stroke * 0.9))
            }
            .offset(y: 39 * s)

            // Top shutter block
            RoundedRectangle(cornerRadius: 7 * s)
                .fill(HangulGOColor.volt500)
                .frame(width: 24 * s, height: 14 * s)
                .overlay(RoundedRectangle(cornerRadius: 7 * s).stroke(HangulGOColor.onyx800, lineWidth: stroke))
                .offset(x: -14 * s, y: -30 * s)

            // Camera body
            RoundedRectangle(cornerRadius: 20 * s, style: .continuous)
                .fill(HangulGOColor.popViolet)
                .frame(width: 80 * s, height: 58 * s)
                .overlay(
                    RoundedRectangle(cornerRadius: 20 * s, style: .continuous)
                        .stroke(HangulGOColor.onyx800, lineWidth: stroke)
                )
                .offset(y: 3 * s)

            // Lens
            ZStack {
                Circle()
                    .fill(HangulGOColor.paper50)
                    .frame(width: 40 * s, height: 40 * s)
                    .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: stroke))

                Circle()
                    .fill(HangulGOColor.onyx800)
                    .frame(width: 22 * s, height: 22 * s)

                Circle()
                    .fill(HangulGOColor.volt500)
                    .frame(width: 7 * s, height: 7 * s)
                    .offset(x: 4 * s, y: -4 * s)
            }
            .offset(y: 3 * s)

            // "한글" pill badge
            Text("한글")
                .font(.system(size: 11 * s, weight: .black))
                .foregroundStyle(HangulGOColor.onyx800)
                .padding(.horizontal, 8 * s)
                .padding(.vertical, 4 * s)
                .background(HangulGOColor.volt500)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: max(1.4, 2.5 * s)))
                .rotationEffect(.degrees(8))
                .offset(x: 32 * s, y: -34 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 20) {
        MascotFlowerBatchimView(size: 64)
        MascotCapCharView(size: 72)
        MascotCamHangulView(size: 64)
    }
    .padding()
    .background(HangulGOColor.paper100)
}
