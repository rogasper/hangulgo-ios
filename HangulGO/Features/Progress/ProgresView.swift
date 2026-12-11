import SwiftUI

struct ProgresView: View {
    let tts: KoreanTTSService
    let metrics: [MasteryMetricEntity]
    let averageMasteryPct: Int
    let streakDays: Int

    private let roadmapPhases: [(phase: String, label: String, pct: String, active: Bool)] = [
        ("Minggu 1–4", "Hangul, Batchim & HVPT Intensif", "85%", true),
        ("Bulan 2–3", "Blocked Domain Decks & Spec Fading", "35%", false),
        ("Bulan 4–6", "Raw Spec 98% Coverage & Meeting", "10%", false)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                headerSection

                VStack(spacing: 14) {
                    heatmapCard
                    roadmapCard
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
    }

    private var headerSection: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("KOMPETENSI & ROADMAP < 6 BULAN")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(HangulGOColor.volt400)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Capsule())

                    Text("Mastery & Lexical Coverage")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                }

                Spacer()

                MascotCamHangulView(size: 56)
            }

            HStack(spacing: 8) {
                VStack(spacing: 3) {
                    Text("\(averageMasteryPct)%")
                        .font(.system(size: 18, weight: .black))
                        .foregroundStyle(HangulGOColor.volt400)
                    Text("MASTERY HURUF")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(HangulGOColor.slate300)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(HangulGOColor.onyx800)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))

                VStack(spacing: 3) {
                    Text("95.4%")
                        .font(.system(size: 18, weight: .black))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("SPEC COVERAGE")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(HangulGOColor.slate500)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 16, shadow: .small)

                VStack(spacing: 3) {
                    Text("\(streakDays) Hari")
                        .font(.system(size: 18, weight: .black))
                        .foregroundStyle(HangulGOColor.popViolet)
                    Text("STREAK AKTIF")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(HangulGOColor.slate500)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 16, shadow: .small)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 18)
        .background(
            LinearGradient(
                colors: [HangulGOColor.volt500, HangulGOColor.paper100],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 24,
                bottomTrailingRadius: 24,
                topTrailingRadius: 0
            )
        )
    }

    private var heatmapCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mastery Heatmap (Trigger Buta Latin >= 85%)")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("Ketuk huruf untuk mendengar pelafalan")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(HangulGOColor.slate500)
                }
                Spacer()
                Text("Avg \(averageMasteryPct)%")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(HangulGOColor.volt400)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Capsule())
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 6) {
                ForEach(metrics, id: \.glyph) { metric in
                    Button {
                        tts.speak(metric.glyph, rate: 0.95, pitch: 1.0)
                    } label: {
                        VStack(spacing: 2) {
                            Text(metric.glyph)
                                .font(.system(size: 15, weight: .black))
                                .foregroundStyle(HangulGOColor.onyx800)
                            Text("\(metric.accuracyPct)%")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(HangulGOColor.onyx800.opacity(0.8))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(tileColor(for: metric.accuracyPct))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(HangulGOColor.onyx800, lineWidth: 2)
                        )
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }

    private func tileColor(for pct: Int) -> Color {
        if pct >= 85 {
            return HangulGOColor.volt400
        } else if pct >= 75 {
            return HangulGOColor.paper100
        } else {
            return HangulGOColor.popCoral.opacity(0.25)
        }
    }

    private var roadmapCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Peta Target < 6 Bulan")
                .font(.system(size: 13, weight: .heavy))
                .foregroundStyle(HangulGOColor.onyx800)

            ForEach(roadmapPhases, id: \.phase) { item in
                HStack {
                    Text("\(item.phase) · \(item.label)")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Spacer()
                    Text(item.pct)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HangulGOColor.onyx800)
                }
                .padding(11)
                .background(item.active ? HangulGOColor.volt300.opacity(0.45) : HangulGOColor.paper100)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(item.active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1.5)
                )
            }
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }
}
