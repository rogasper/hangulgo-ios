import SwiftUI

struct StudySessionView: View {
    @Bindable var session: AppSessionState
    let tts: KoreanTTSService
    let payload: SeedPayload?
    let xp: Int
    let noRomanizationActive: Bool
    let onToggleNoRomanization: () -> Void
    let onEarnXP: (Int) -> Void
    let onRecordMastery: (String, Bool) -> Void
    let onReviewWordWithFSRS: (String) -> Void
    
    private let modes: [(index: Int, shortTitle: String)] = [
        (1, "1. Blok & Batchim"),
        (2, "2. HVPT Ear"),
        (3, "3. Spec Fading"),
        (4, "4. Dikte Blok")
    ]

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(showsIndicators: false) {
                Group {
                    switch session.studyModeIndex {
                    case 1:
                        StudyMode1SyllableView(
                            tts: tts,
                            soundShiftCards: payload?.soundShiftCards ?? [],
                            noRomanizationActive: noRomanizationActive,
                            onEarnXP: onEarnXP,
                            onRecordMastery: onRecordMastery
                        )
                    case 2:
                        StudyMode2EarDrillView(
                            tts: tts,
                            profiles: payload?.hvptProfiles ?? [],
                            drills: payload?.minimalPairDrills ?? [],
                            noRomanizationActive: noRomanizationActive,
                            onEarnXP: onEarnXP
                        )
                    case 3:
                        StudyMode3SpecDeconstructorView(
                            tts: tts,
                            specs: payload?.specSentences ?? [],
                            noRomanizationActive: noRomanizationActive,
                            onEarnXP: onEarnXP
                        )
                    default:
                        StudyMode4DictationView(
                            tts: tts,
                            items: payload?.dictationItems ?? [],
                            onEarnXP: onEarnXP,
                            onReviewWordWithFSRS: onReviewWordWithFSRS
                        )
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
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
