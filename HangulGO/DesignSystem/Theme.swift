import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum HangulGOColor {
    // Acid Volt Lime
    static let volt300 = Color(hex: 0xEEFF80)
    static let volt400 = Color(hex: 0xE2FF54)
    static let volt500 = Color(hex: 0xD9F93D)
    static let volt600 = Color(hex: 0xBFE41A)

    // Matte Charcoal (Onyx)
    static let onyx950 = Color(hex: 0x101114)
    static let onyx900 = Color(hex: 0x141518)
    static let onyx850 = Color(hex: 0x18191C)
    static let onyx800 = Color(hex: 0x1C1D21)
    static let onyx700 = Color(hex: 0x27292F)

    // Paper Neutrals
    static let paper50 = Color(hex: 0xFFFFFF)
    static let paper100 = Color(hex: 0xF7F8FA)
    static let paper200 = Color(hex: 0xECEEF2)

    // Semantic Pop Accents
    static let popViolet = Color(hex: 0x9B7BFF)
    static let popCoral = Color(hex: 0xFF6B4A)
    static let popSky = Color(hex: 0x38BDF8)
    static let popMint = Color(hex: 0x22C55E)

    // Supporting Slates
    static let slate500 = Color(hex: 0x64748B)
    static let slate400 = Color(hex: 0x94A3B8)
    static let slate300 = Color(hex: 0xCBD5E1)
    static let slate200 = Color(hex: 0xE2E8F0)
}

enum NeoShadowSize: CGFloat, Sendable {
    case small = 2
    case regular = 4
    case large = 6
}

struct NeoPressButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

extension View {
    func neoStickerCard(
        fill: Color = HangulGOColor.paper50,
        borderColor: Color = HangulGOColor.onyx800,
        cornerRadius: CGFloat = 24,
        borderWidth: CGFloat = 2,
        shadow: NeoShadowSize = .regular
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return self
            .background(
                ZStack {
                    shape
                        .fill(HangulGOColor.onyx800)
                        .offset(x: 0, y: shadow.rawValue)
                    shape
                        .fill(fill)
                }
            )
            .overlay(
                shape
                    .stroke(borderColor, lineWidth: borderWidth)
            )
    }

    func neoStickerPill(
        fill: Color,
        borderColor: Color = HangulGOColor.onyx800,
        borderWidth: CGFloat = 2,
        shadow: NeoShadowSize? = .small
    ) -> some View {
        let shape = Capsule(style: .continuous)
        return self
            .background(
                ZStack {
                    if let shadow {
                        shape
                            .fill(HangulGOColor.onyx800)
                            .offset(x: 0, y: shadow.rawValue)
                    }
                    shape
                        .fill(fill)
                }
            )
            .overlay(
                shape
                    .stroke(borderColor, lineWidth: borderWidth)
            )
    }

    func noRomanizationBlur(active: Bool, isPeeked: Bool) -> some View {
        let blurred = active && !isPeeked
        return self
            .blur(radius: blurred ? 5 : 0)
            .opacity(blurred ? 0.4 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: blurred)
    }
}

/// Renders romanization text that blurs automatically when No-Romanization mode is active,
/// and supports tap or long-press as an emergency peek.
struct PeekableRomanizationText: View {
    let text: String
    let noRomanizationActive: Bool
    var font: Font = .system(size: 11, weight: .bold, design: .monospaced)
    var color: Color = HangulGOColor.popViolet
    var showUnderlineWhenActive: Bool = true

    @State private var isPeeked = false

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .underline(noRomanizationActive && showUnderlineWhenActive, pattern: .dot)
            .noRomanizationBlur(active: noRomanizationActive, isPeeked: isPeeked)
            .contentShape(Rectangle())
            .onTapGesture {
                guard noRomanizationActive else { return }
                withAnimation(.easeInOut(duration: 0.18)) {
                    isPeeked.toggle()
                }
            }
            .onLongPressGesture(minimumDuration: 0.25) {
                guard noRomanizationActive else { return }
                withAnimation(.easeInOut(duration: 0.18)) {
                    isPeeked = true
                }
            }
    }
}
