import SwiftUI

struct FSRSReviewSessionView: View {
    @Bindable var session: AppSessionState
    let tts: KoreanTTSService
    let dueCards: [VocabCardEntity]
    let allCards: [VocabCardEntity]
    let scheduler: FSRS6Scheduler
    let freezeNewCards: Bool
    let xp: Int
    let noRomanizationActive: Bool
    let onToggleNoRomanization: () -> Void
    let onRateCard: (VocabCardEntity, ReviewRating) -> Void
    
    @State private var queueIds: [String] = []
    @State private var initialTotal: Int = 0
    @State private var isAnswerRevealed: Bool = false
    @State private var reviewedCount: Int = 0
    @State private var earnedXP: Int = 0
    @State private var didInitialize: Bool = false
    
    private var currentCard: VocabCardEntity? {
        guard let nextId = queueIds.first else { return nil }
        return allCards.first(where: { $0.cardId == nextId })
    }
    
    private var progressFraction: CGFloat {
        guard initialTotal > 0 else { return 0 }
        let completed = max(0, initialTotal - queueIds.count)
        return min(1.0, CGFloat(completed) / CGFloat(initialTotal))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            topBar
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if initialTotal == 0 {
                        emptyOrFrozenState
                    } else if let card = currentCard {
                        activeCardContent(card)
                    } else {
                        completedState
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
            }
            .background(HangulGOColor.paper100)
        }
        .background(HangulGOColor.paper100.ignoresSafeArea())
        .onAppear {
            guard !didInitialize else { return }
            didInitialize = true
            let ids = dueCards.map(\.cardId)
            queueIds = ids
            initialTotal = ids.count
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    session.closeFSRSReview()
                } label: {
                    HangulGOIcon(kind: .close, size: 15, color: HangulGOColor.paper50)
                        .frame(width: 34, height: 34)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Circle())
                }
                .buttonStyle(NeoPressButtonStyle())
                
                VStack(spacing: 5) {
                    HStack {
                        Text("FSRS-6 REVIEW")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                        Spacer()
                        Text("Sisa \(queueIds.count) · \(xp) XP")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(HangulGOColor.onyx800.opacity(0.2))
                            Capsule()
                                .fill(HangulGOColor.onyx800)
                                .frame(width: geo.size.width * progressFraction)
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
    
    // MARK: - Stub sementara (diganti di bagian berikutnya)
    private func activeCardContent(_ card: VocabCardEntity) -> some View {
        let previews = scheduler.previewIntervals(snapshot: card.fsrsSnapshot)
        
        return VStack(spacing: 16) {
            // Front Prompt Card
            VStack(spacing: 16) {
                HStack {
                    Text("#\(card.tagKey)")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(HangulGOColor.volt500)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
                    
                    Spacer()
                    
                    Text(card.stateRaw)
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundStyle(HangulGOColor.paper50)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(stateBadgeColor(for: card.stateRaw))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
                }
                
                VStack(spacing: 8) {
                    Text(card.hangul)
                        .font(.system(size: 46, weight: .black))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.top, 10)
                    
                    Text("Ucapkan dalam hati dan ingat artinya sebelum membuka jawaban.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HangulGOColor.slate500)
                        .multilineTextAlignment(.center)
                }
                
                HStack(spacing: 10) {
                    Button {
                        tts.speak(card.hangul, rate: 0.95, pitch: 1.0)
                    } label: {
                        HStack(spacing: 6) {
                            if tts.isSpeaking {
                                AnimatedWaveformIcon(isAnimating: true, size: 14, color: HangulGOColor.onyx800)
                            } else {
                                HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.onyx800)
                            }
                            Text("Putar 1.0x")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .neoStickerPill(fill: HangulGOColor.volt500)
                    }
                    .buttonStyle(NeoPressButtonStyle())
                    
                    Button {
                        tts.speak(card.hangul, rate: 0.65, pitch: 1.0)
                    } label: {
                        HStack(spacing: 5) {
                            HangulGOIcon(kind: .turtle, size: 13, color: HangulGOColor.volt400)
                            Text("0.65x")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(HangulGOColor.paper50)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
                .padding(.bottom, 6)
            }
            .frame(maxWidth: .infinity)
            .padding(18)
            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
            
            if !isAnswerRevealed {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isAnswerRevealed = true
                    }
                } label: {
                    HStack(spacing: 8) {
                        HangulGOIcon(kind: .eye, size: 16, color: HangulGOColor.onyx800)
                        Text("Tampilkan Jawaban")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .neoStickerPill(fill: HangulGOColor.volt500, borderWidth: 2, shadow: .regular)
                }
                .buttonStyle(NeoPressButtonStyle())
            } else {
                // Dark Answer & Articulation Panel
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        if card.spokenHangul != card.hangul {
                            Text("Terucap: [\(card.spokenHangul)]")
                                .font(.system(size: 11,weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(HangulGOColor.volt400)
                                .clipShape(Capsule())
                        }
                        
                        PeekableRomanizationText(
                            text: card.romanization,
                            noRomanizationActive: noRomanizationActive,
                            font: .system(size: 12, weight: .bold, design: .monospaced),
                            color: HangulGOColor.popSky
                        )
                        
                        Spacer()
                    }
                
                Text(card.meaningId)
                    .font(.system(size: 17, weight: .black))
                    .foregroundStyle(HangulGOColor.paper50)
                
                Divider()
                    .overlay(HangulGOColor.paper50.opacity(0.18))
                
                VStack(alignment: .leading, spacing: 3) {
                    Text("ANALISIS BATCHIM & PELAFALAN")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.volt400)
                    Text(card.batchimBreakdown)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(HangulGOColor.slate300)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .neoStickerCard(fill: HangulGOColor.onyx800, borderColor: HangulGOColor.onyx800, cornerRadius: 22)
            
            // 4-Button FSRS-6 Rating Bar
            VStack(alignment: .leading, spacing: 8) {
                Text("SEBERAPA MUDAH KARTU INI DIINGAT?")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.slate500)
                
                HStack(spacing: 8) {
                    ratingButton(card: card, rating: .again, label: "Again", interval: previews[.again] ?? "10m", fill: HangulGOColor.popCoral, textColor: HangulGOColor.paper50)
                    ratingButton(card: card, rating: .hard, label: "Hard", interval: previews[.hard] ?? "1 hr", fill: HangulGOColor.paper200, textColor: HangulGOColor.onyx800)
                    ratingButton(card: card, rating: .good, label: "Good", interval: previews[.good] ?? "3 hr", fill: HangulGOColor.volt500, textColor: HangulGOColor.onyx800)
                    ratingButton(card: card, rating: .easy, label: "Easy", interval: previews[.easy] ?? "8 hr", fill: HangulGOColor.popSky, textColor: HangulGOColor.onyx800)
                }
            }
        }
    }
}
    
    private func ratingButton(
        card: VocabCardEntity,
        rating: ReviewRating,
        label: String,
        interval: String,
        fill: Color,
        textColor: Color
    ) -> some View {
        Button {
            handleRating(card: card, rating: rating)
        } label: {
            VStack(spacing: 3) {
                Text(label)
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(textColor)
                Text(interval)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(textColor.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .neoStickerCard(fill: fill, cornerRadius: 16, shadow: .small)
        }
        .buttonStyle(NeoPressButtonStyle())
    }
    
    private func handleRating(card: VocabCardEntity, rating: ReviewRating) {
        onRateCard(card, rating)
        reviewedCount += 1
        earnedXP += 15
        
        if !queueIds.isEmpty {
            let currentId = queueIds.removeFirst()
            if rating == .again {
                queueIds.append(currentId)
            }
        }
        
        withAnimation(.easeInOut(duration: 0.18)) {
            isAnswerRevealed = false
        }
    }
    
    private func stateBadgeColor(for stateRaw: String) -> Color {
        switch stateRaw {
        case FSRSState.new.rawValue:
            return HangulGOColor.popViolet
        case FSRSState.learning.rawValue, FSRSState.relearning.rawValue:
            return HangulGOColor.popCoral
        default:
            return HangulGOColor.onyx800
        }
    }
    
    private var emptyOrFrozenState: some View {
        VStack(spacing: 16) {
            MascotBatchimStackView(size: 68)
            
            Text(freezeNewCards ? "Kartu Baru Sedang Dibekukan" : "Semua Ulasan Sudah Selesai")
                .font(.system(size: 19, weight: .black))
                .foregroundStyle(HangulGOColor.onyx800)
                .multilineTextAlignment(.center)
            
            Text(freezeNewCards ? "Mode Anti-Backlog aktif dan belum ada kartu ulasan yang jatuh tempo hari ini. Matikan Freeze Baru di Beranda jika ingin menambah kartu baru." : "Antrean FSRS-6 sedang kosong. Lanjutkan latihan aktif lewat 4 mode belajar.")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(HangulGOColor.slate500)
                .multilineTextAlignment(.center)
            
            Button {
                session.openStudy(mode: 1)
            } label: {
                HStack(spacing: 6) {
                    Text("Buka 4 Mode Belajar")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                    HangulGOIcon(kind: .arrowRight, size: 14, color: HangulGOColor.onyx800)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .neoStickerPill(fill: HangulGOColor.volt500)
            }
            .buttonStyle(NeoPressButtonStyle())
        }
        .padding(22)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }
    
    private var completedState: some View {
        VStack(spacing: 16) {
            MascotSyllableBotView(size: 72)
            
            Text("Sesi FSRS-6 Selesai!")
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(HangulGOColor.onyx800)
            
            HStack(spacing: 10) {
                VStack(spacing: 2) {
                    Text("\(reviewedCount)")
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(HangulGOColor.volt400)
                    Text("KARTU DIULAS")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(HangulGOColor.slate300)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(HangulGOColor.onyx800)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                VStack(spacing: 2) {
                    Text("+\(earnedXP) XP")
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("BONUS REVIEW")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800.opacity(0.75))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(HangulGOColor.volt500)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))
            }
            
            Button {
                session.closeFSRSReview()
            } label: {
                Text("Kembali ke Beranda")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(HangulGOColor.paper50)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Capsule())
            }
            .buttonStyle(NeoPressButtonStyle())
        }
        .padding(22)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }
}
