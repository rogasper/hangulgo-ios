import SwiftUI

struct StudySessionView: View {
    @Bindable var session: AppSessionState
    let tts: KoreanTTSService
    let payload: SeedPayload?
    let writingProgress: [String: WritingProgressEntity]
    let xp: Int
    let noRomanizationActive: Bool
    let onToggleNoRomanization: () -> Void
    let onEarnXP: (Int) -> Void
    let onRecordMastery: (String, Bool) -> Void
    let onRecordWritingStep: (String) -> Void
    let onResetWritingGlyph: (String) -> Void
    let onReviewWordWithFSRS: (String) -> Void

    private let modes: [(index: Int, shortTitle: String)] = [
        (1, "Blok"),
        (2, "HVPT"),
        (3, "Spec"),
        (4, "Dikte")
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
                            writingProgress: writingProgress,
                            noRomanizationActive: noRomanizationActive,
                            onEarnXP: onEarnXP,
                            onRecordMastery: onRecordMastery,
                            onRecordWritingStep: onRecordWritingStep,
                            onResetWritingGlyph: onResetWritingGlyph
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
                .padding(20)
                .padding(.bottom, 28)
            }
            .background(HangulGOColor.paper100)
        }
        .background(HangulGOColor.paper100.ignoresSafeArea())
    }

    private var topBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    session.closeStudy()
                } label: {
                    HangulGOIcon(kind: .close, size: 15, color: HangulGOColor.onyx800)
                        .frame(width: 34, height: 34)
                        .background(HangulGOColor.paper100)
                        .clipShape(Circle())
                }
                .buttonStyle(NeoPressButtonStyle())

                VStack(spacing: 6) {
                    HStack {
                        Text("Mode \(session.studyModeIndex) dari 4")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(HangulGOColor.onyx800)
                        Spacer()
                        Text("\(xp) XP")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(HangulGOColor.slate500)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(HangulGOColor.paper200)
                            Capsule()
                                .fill(HangulGOColor.onyx800)
                                .frame(width: geo.size.width * CGFloat(session.studyModeIndex) / 4.0)
                        }
                    }
                    .frame(height: 5)
                }

                Button(action: onToggleNoRomanization) {
                    HStack(spacing: 4) {
                        HangulGOIcon(
                            kind: noRomanizationActive ? .eyeOff : .eye,
                            size: 12,
                            color: noRomanizationActive ? HangulGOColor.popCoral : HangulGOColor.slate500
                        )
                        Text(noRomanizationActive ? "Buta" : "Latin")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(noRomanizationActive ? HangulGOColor.popCoral : HangulGOColor.onyx800)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .neoStickerPill(
                        fill: noRomanizationActive ? HangulGOColor.popCoral.opacity(0.12) : HangulGOColor.paper100,
                        borderColor: noRomanizationActive ? HangulGOColor.popCoral.opacity(0.4) : HangulGOColor.slate200
                    )
                }
                .buttonStyle(NeoPressButtonStyle())
            }

            HStack(spacing: 4) {
                ForEach(modes, id: \.index) { mode in
                    let active = session.studyModeIndex == mode.index
                    Button {
                        session.studyModeIndex = mode.index
                    } label: {
                        Text(mode.shortTitle)
                            .font(.system(size: 11, weight: active ? .bold : .medium))
                            .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.slate500)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? HangulGOColor.onyx800 : Color.clear)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
            .padding(4)
            .background(HangulGOColor.paper100)
            .clipShape(Capsule())
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 14)
        .background(HangulGOColor.paper50)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(HangulGOColor.slate200)
                .frame(height: 1)
        }
    }
}
