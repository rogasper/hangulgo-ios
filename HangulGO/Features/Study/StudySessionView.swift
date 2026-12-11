import SwiftUI

struct StudySessionView: View {
    @Bindable var session: AppSessionState
    let xp: Int
    let noRomanizationActive: Bool
    let onToggleNoRomanization: () -> Void

    private let modes: [(index: Int, shortTitle: String, fullTitle: String, summary: String)] = [
        (1, "1. Blok & Batchim", "Perakit Suku Kata & Simulasi Batchim", "Merakit 초성 + 중성 + 받침 real-time dengan diagram blueprint dan kuis aktif geser bunyi liaison."),
        (2, "2. HVPT Ear", "HVPT Minimal Pair Ear Drill", "Latihan diskriminasi bunyi dengan 4 profil suara ko-KR, kecepatan 0.65x, dan penjelasan artikulasi eksplisit."),
        (3, "3. Spec Fading", "Spec Sentence Deconstructor (3-Stage)", "Memecah kalimat spesifikasi sistem dengan 3 tahap fading (Worked Example -> Cloze -> Raw Spec)."),
        (4, "4. Dikte Blok", "Blocked Domain Dictation & Block Assembler", "Menyusun ubin Jamo dasar menjadi blok suku kata Hangul per domain FinTech.")
    ]

    private var activeModeMeta: (index: Int, shortTitle: String, fullTitle: String, summary: String) {
        modes.first(where: { $0.index == session.studyModeIndex }) ?? modes[0]
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("MODE \(activeModeMeta.index) / 4")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(HangulGOColor.volt500)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 1))

                            Spacer()

                            Text(noRomanizationActive ? "Buta Latin Aktif" : "Latin Terlihat")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(HangulGOColor.popViolet)
                        }

                        Text(activeModeMeta.fullTitle)
                            .font(.system(size: 18, weight: .black))
                            .foregroundStyle(HangulGOColor.onyx800)

                        Text(activeModeMeta.summary)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(HangulGOColor.slate500)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            HangulGOIcon(kind: .bolt, size: 13, color: HangulGOColor.volt400)
                            Text("SIAP UNTUK STEP 2.4")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(HangulGOColor.volt400)
                        }
                        Text("Shell Sesi Belajar Aktif sudah terhubung dengan Floating Pill Dock dan SwiftData. Pada Step 2.4, seluruh 4 mode interaktif penuh akan ditempatkan di area ini.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(HangulGOColor.slate300)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .neoStickerCard(fill: HangulGOColor.onyx800, borderColor: HangulGOColor.onyx800, cornerRadius: 24)
                }
                .padding(16)
            }
            .background(HangulGOColor.paper100)
        }
        .background(HangulGOColor.paper100.ignoresSafeArea())
    }

    private var topBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    session.closeStudy()
                } label: {
                    HangulGOIcon(kind: .close, size: 15, color: HangulGOColor.paper50)
                        .frame(width: 34, height: 34)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Circle())
                }
                .buttonStyle(NeoPressButtonStyle())

                VStack(spacing: 5) {
                    HStack {
                        Text("SESI BELAJAR · FSRS-6")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                        Spacer()
                        Text("Mode \(session.studyModeIndex)/4 · \(xp) XP")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(HangulGOColor.onyx800.opacity(0.2))
                            Capsule()
                                .fill(HangulGOColor.onyx800)
                                .frame(width: geo.size.width * CGFloat(session.studyModeIndex) / 4.0)
                        }
                    }
                    .frame(height: 8)
                }

                Button(action: onToggleNoRomanization) {
                    HStack(spacing: 4) {
                        HangulGOIcon(
                            kind: noRomanizationActive ? .eyeOff : .eye,
                            size: 12,
                            color: noRomanizationActive ? HangulGOColor.paper50 : HangulGOColor.onyx800
                        )
                        Text(noRomanizationActive ? "Buta Latin" : "Latin")
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(noRomanizationActive ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .neoStickerPill(
                        fill: noRomanizationActive ? HangulGOColor.popCoral : HangulGOColor.paper50,
                        borderColor: HangulGOColor.onyx800,
                        borderWidth: 2,
                        shadow: nil
                    )
                }
                .buttonStyle(NeoPressButtonStyle())
            }

            HStack(spacing: 5) {
                ForEach(modes, id: \.index) { mode in
                    let active = session.studyModeIndex == mode.index
                    Button {
                        session.studyModeIndex = mode.index
                    } label: {
                        Text(mode.shortTitle)
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(active ? HangulGOColor.volt400 : HangulGOColor.onyx800)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .neoStickerPill(
                                fill: active ? HangulGOColor.onyx800 : HangulGOColor.paper50.opacity(0.92),
                                borderColor: HangulGOColor.onyx800,
                                borderWidth: 2,
                                shadow: active ? .small : nil
                            )
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(HangulGOColor.volt500)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(HangulGOColor.onyx800)
                .frame(height: 2)
        }
    }
}
