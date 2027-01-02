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
            VStack(spacing: 20) {
                headerSection
                statsCard
                heatmapCard
                roadmapCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
    }

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Progres")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .tracking(-0.4)
                Text("Target kompetensi < 6 bulan")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(HangulGOColor.slate500)
            }
            Spacer()
            MascotSpecChipView(size: 44)
        }
    }

    private var statsCard: some View {
        HStack(spacing: 0) {
            statCol(value: "\(averageMasteryPct)%", label: "Mastery")
            statCol(value: "95.4%", label: "Spec Coverage")
            statCol(value: "\(streakDays) Hari", label: "Streak")
        }
        .padding(.vertical, 16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }

    private func statCol(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(HangulGOColor.onyx800)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(HangulGOColor.slate500)
        }
        .frame(maxWidth: .infinity)
    }

    private var heatmapCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mastery Heatmap")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("Ketuk huruf untuk mendengar pelafalan")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate500)
                }
                Spacer()
                Text("Avg \(averageMasteryPct)%")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(HangulGOColor.paper100)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                ForEach(metrics, id: \.glyph) { metric in
                    Button {
                        tts.speak(metric.glyph, rate: 0.95, pitch: 1.0)
                    } label: {
                        VStack(spacing: 2) {
                            Text(metric.glyph)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(HangulGOColor.onyx800)
                            Text("\(metric.accuracyPct)%")
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundStyle(HangulGOColor.slate500)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(tileColor(for: metric.accuracyPct))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(HangulGOColor.slate200, lineWidth: 1)
                        )
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }

    private func tileColor(for pct: Int) -> Color {
        if pct >= 85 {
            return HangulGOColor.volt500.opacity(0.32)
        } else if pct >= 75 {
            return HangulGOColor.paper100
        } else {
            return HangulGOColor.popCoral.opacity(0.14)
        }
    }

    private var roadmapCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Peta Target < 6 Bulan")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(HangulGOColor.onyx800)
                .padding(.bottom, 8)

            ForEach(Array(roadmapPhases.enumerated()), id: \.element.phase) { idx, item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.phase)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(item.active ? HangulGOColor.onyx800 : HangulGOColor.slate500)
                        Text(item.label)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    Spacer()
                    Text(item.pct)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(item.active ? HangulGOColor.volt500.opacity(0.45) : HangulGOColor.paper100)
                        .clipShape(Capsule())
                }
                .padding(.vertical, 10)

                if idx < roadmapPhases.count - 1 {
                    Divider().overlay(HangulGOColor.paper200)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }
}
