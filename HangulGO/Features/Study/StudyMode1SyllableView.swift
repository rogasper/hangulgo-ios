import SwiftUI

struct StudyMode1SyllableView: View {
    let tts: KoreanTTSService
    let soundShiftCards: [SoundShiftCardSeed]
    let noRomanizationActive: Bool
    let onEarnXP: (Int) -> Void
    let onRecordMastery: (String, Bool) -> Void
    
    @State private var selInitial: String = "ㅎ"
    @State private var selVowel: String = "ㅗ"
    @State private var selBatchim: String = "ㄱ"
    @State private var selectedShiftId: String = "hwagin"
    @State private var pickedShiftChoice: String? = nil
    @State private var rewardedShiftIds: Set<String> = []
    @State private var arrowPulse: Bool = false
    
    private var assembled: String {
        HangulEngine.assembleSyllable(initial: selInitial, vowel: selVowel, batchim: selBatchim)
    }
    
    private var assembledRom: String {
        HangulEngine.romanize(initial: selInitial, vowel: selVowel, batchim: selBatchim)
    }
    
    private var activeVowel: VowelOption {
        HangulEngine.vowels.first(where: { $0.glyph == selVowel}) ?? HangulEngine.vowels[0]
    }
    
    private var activeBatchim: BatchimOption {
        HangulEngine.batchims.first(where: { $0.glyph == selBatchim }) ?? HangulEngine.batchims[0]
    }
    
    private var activeShift: SoundShiftCardSeed? {
        soundShiftCards.first(where: { $0.id == selectedShiftId}) ?? soundShiftCards.first
    }
    
    var body: some View {
        VStack(spacing: 14) {
            blockBuilderCard
            if let shift = activeShift {
                soundShiftCard(shift)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                arrowPulse = true
            }
        }
    }
    
    private var blockBuilderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("INTERLEAVED BLOCK BUILDER")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(HangulGOColor.volt500)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 1))
                Spacer()
                
                Button {
                    tts.speak(assembled, rate: 0.95, pitch: 1.0)
                } label: {
                    HStack(spacing: 6) {
                        if tts.isSpeaking {
                            AnimatedWaveformIcon(isAnimating: true, size: 14, color: HangulGOColor.volt400)
                        } else {
                            HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.volt400)
                        }
                        Text("Bunyikan")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(HangulGOColor.volt400)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Capsule())
                }
                .buttonStyle(NeoPressButtonStyle())
            }
            
            // Dark preview + geometric blueprint
            HStack(spacing: 12) {
                Text(assembled)
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .frame(width: 64, height: 64)
                    .background(HangulGOColor.volt500)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(HangulGOColor.paper50, lineWidth: 2))
                
                blueprintDiagram
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("\(selInitial)+\(selVowel)\(selBatchim.isEmpty ? "" : "+\(selBatchim)")")
                            .font(.system(size: 12, weight: .heavy, design: .monospaced))
                            .foregroundStyle(HangulGOColor.volt400)
                        
                        PeekableRomanizationText(
                            text: "[\(assembledRom)]",
                            noRomanizationActive: noRomanizationActive,
                            font: .system(size: 12, weight: .heavy, design: .monospaced),
                            color: HangulGOColor.popSky
                        )
                    }
                    
                    Text(activeVowel.orient)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HangulGOColor.slate300)
                    
                    Text(activeBatchim.sound)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(HangulGOColor.volt400)
                }
                
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(HangulGOColor.onyx800)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            // 1. Initial Consonants
            VStack(alignment: .leading, spacing: 6) {
                Text("1. KONSONAN AWAL (초성)")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(HangulGOColor.slate500)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 5), spacing: 5) {
                    ForEach(HangulEngine.initialConsonants) { item in
                        let active = selInitial == item.glyph
                        Button {
                            selInitial = item.glyph
                        } label: {
                            VStack(spacing: 2) {
                                Text(item.glyph)
                                    .font(.system(size: 15, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                PeekableRomanizationText(
                                    text: item.hint,
                                    noRomanizationActive: noRomanizationActive,
                                    font: .system(size: 8, weight: .bold, design: .monospaced),
                                    color: HangulGOColor.slate500,
                                    showUnderlineWhenActive: false
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(active ? HangulGOColor.volt500 : HangulGOColor.paper100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 2))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }
            // 2. Vowels
            VStack(alignment: .leading, spacing: 6) {
                Text("2. VOKAL (중성)")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(HangulGOColor.slate500)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 7), spacing: 5) {
                    ForEach(HangulEngine.vowels) { item in
                        let active = selVowel == item.glyph
                        Button {
                            selVowel = item.glyph
                        } label: {
                            VStack(spacing: 2) {
                                Text(item.glyph)
                                    .font(.system(size: 15, weight: .heavy))
                                    .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                                PeekableRomanizationText(
                                    text: item.rom,
                                    noRomanizationActive: noRomanizationActive,
                                    font: .system(size: 8, weight: .bold, design: .monospaced),
                                    color: active ? HangulGOColor.paper50.opacity(0.9) : HangulGOColor.slate500,
                                    showUnderlineWhenActive: false
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(active ? HangulGOColor.popViolet : HangulGOColor.paper100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 2)
                            )
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }
            // 3. Batchims
            VStack(alignment: .leading, spacing: 6) {
                Text("3. BATCHIM / KONSONAN AKHIR (받침)")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.slate500)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 4), spacing: 5) {
                    ForEach(HangulEngine.batchims) { item in
                        let active = selBatchim == item.glyph
                        Button {
                            selBatchim = item.glyph
                        } label: {
                            VStack(spacing: 2) {
                                Text(item.label)
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                                
                                PeekableRomanizationText(
                                    text: item.rom.isEmpty ? "tanpa" : "-\(item.rom)",
                                    noRomanizationActive: noRomanizationActive,
                                    font: .system(size: 8, weight: .bold, design: .monospaced),
                                    color: active ? HangulGOColor.paper50.opacity(0.9) : HangulGOColor.slate500,
                                    showUnderlineWhenActive: false
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(active ? HangulGOColor.popCoral : HangulGOColor.paper100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 2)
                            )
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }
    
    private var blueprintDiagram: some View {
        let isRight = activeVowel.layoutType == .right
        let hasBatchim = !selBatchim.isEmpty
        
        return VStack(spacing: 3) {
            if isRight {
                HStack(spacing: 3) {
                    blueprintCell("C", fill: HangulGOColor.volt500.opacity(0.25), border: HangulGOColor.volt400, text: HangulGOColor.volt400)
                    blueprintCell("V", fill: HangulGOColor.popViolet.opacity(0.3), border: HangulGOColor.popViolet, text: HangulGOColor.paper50)
                }
            } else {
                VStack(spacing: 3) {
                    blueprintCell("C", fill: HangulGOColor.volt500.opacity(0.25), border: HangulGOColor.volt400, text: HangulGOColor.volt400)
                    blueprintCell("V", fill: HangulGOColor.popViolet.opacity(0.3), border: HangulGOColor.popViolet, text: HangulGOColor.paper50)
                }
            }
            
            Text(hasBatchim ? "받침 \(selBatchim)" : "tanpa 받침")
                .font(.system(size: 8, weight: .heavy, design: .monospaced))
                .foregroundStyle(hasBatchim ? HangulGOColor.paper50 : HangulGOColor.slate400)
                .frame(maxWidth: .infinity)
                .frame(height: 16)
                .background(hasBatchim ? HangulGOColor.popCoral : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(hasBatchim ? HangulGOColor.popCoral : HangulGOColor.slate500,
                                style: hasBatchim ? StrokeStyle(lineWidth: 1) : StrokeStyle(lineWidth: 1, dash: [3, 2])
                           )
                )
        }
        .padding(5)
        .frame(width: 64, height: 64)
        .background(HangulGOColor.onyx900)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
            .stroke(HangulGOColor.slate500, lineWidth: 1))
    }
    
    private func blueprintCell(_ label: String, fill: Color, border: Color, text: Color) -> some View {
        Text(label)
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .foregroundStyle(text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(border, lineWidth: 1))
    }
    
    private func soundShiftCard(_ shift: SoundShiftCardSeed) -> some View {
        let isNasal = shift.ruleType == "nasalization"
        
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Geser Bunyi + Active Retrieval")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)
                Spacer()
                Text(shift.rule)
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(isNasal ? HangulGOColor.onyx800 : HangulGOColor.paper50)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(isNasal ? HangulGOColor.popSky : HangulGOColor.popViolet)
                    .clipShape(Capsule())
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(soundShiftCards) { card in
                        let active = card.id == shift.id
                        Button {
                            selectedShiftId = card.id
                            pickedShiftChoice = nil
                        } label: {
                            Text(card.written)
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundStyle(active ? HangulGOColor.volt400 : HangulGOColor.onyx800)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .neoStickerPill(
                                    fill: active ? HangulGOColor.onyx800 : HangulGOColor.paper100,
                                    borderColor: HangulGOColor.onyx800,
                                    borderWidth: 2,
                                    shadow: active ? .small : nil
                                )
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
                .padding(.vertical, 2)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    VStack(spacing: 2) {
                        Text("TERTULIS")
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundStyle(HangulGOColor.slate400)
                        Text(shift.written)
                            .font(.system(size: 20, weight: .black))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(HangulGOColor.paper50)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.slate300, lineWidth: 1))
                    HangulGOIcon(kind: .arrowRight, size: 16, color: HangulGOColor.onyx800)
                        .frame(width: 32, height: 32)
                        .background(HangulGOColor.volt500)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: 2))
                        .offset(x: arrowPulse ? 3 : -2)
                    
                    VStack(spacing: 2) {
                        Text("TERUCAP")
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundStyle(HangulGOColor.volt400)
                        Text(shift.spoken)
                            .font(.system(size: 20, weight: .black))
                            .foregroundStyle(HangulGOColor.volt400)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(HangulGOColor.onyx800)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                HStack(spacing: 8) {
                    Button {
                        tts.speak(shift.written, rate: 0.95, pitch: 1.0)
                    } label: {
                        HStack(spacing: 5) {
                            HangulGOIcon(kind: .speaker, size: 12, color: HangulGOColor.onyx800)
                            Text("Putar 1.0x")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .neoStickerPill(fill: HangulGOColor.volt500)
                    }
                    .buttonStyle(NeoPressButtonStyle())
                    
                    Button {
                        tts.speak(shift.written, rate: 0.65, pitch: 1.0)
                    } label: {
                        HStack(spacing: 5) {
                            HangulGOIcon(kind: .turtle, size: 12, color: HangulGOColor.volt400)
                            Text("0.65x Lambat")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(HangulGOColor.paper50)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(NeoPressButtonStyle())
                    
                    Spacer()
                }
                
                Text(shift.arrowDesc)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(HangulGOColor.onyx800.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                
                Divider()
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("TES CEPAT: BAGAIMANA PELAFALAN ALAMI \"\(shift.written)\"?")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                    
                    HStack(spacing: 6) {
                        ForEach(shift.quizChoices, id: \.self) { choice in
                            let isPicked = pickedShiftChoice == choice
                            let isRight = choice == shift.spoken
                            let fillColor: Color = {
                                guard pickedShiftChoice != nil else { return HangulGOColor.paper50 }
                                if isRight { return HangulGOColor.volt500 }
                                if isPicked { return HangulGOColor.popCoral }
                                return HangulGOColor.paper50
                            }()
                            let textColor: Color = (pickedShiftChoice != nil && isPicked && !isRight) ? HangulGOColor.paper50 : HangulGOColor.onyx800
                            
                            Button {
                                let wasAlreadyPicked = pickedShiftChoice != nil
                                pickedShiftChoice = choice
                                if !wasAlreadyPicked {
                                    let metricGlyph = shift.ruleType == "nasalization" ? "비음" : "연음"
                                    onRecordMastery(metricGlyph, isRight)
                                    if isRight {
                                        tts.speak(shift.spoken, rate: 0.95, pitch: 1.0)
                                        if !rewardedShiftIds.contains(shift.id) {
                                            rewardedShiftIds.insert(shift.id)
                                            onEarnXP(15)
                                        }
                                    }
                                }
                            } label: {
                                Text(choice)
                                    .font(.system(size: 13, weight: .heavy))
                                    .foregroundStyle(textColor)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(fillColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }
                }
            }
            .padding(12)
            .background(HangulGOColor.paper100)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }
}

#Preview {
    let payload = try! SeedRepository.loadPayload()
    
    ScrollView {
        StudyMode1SyllableView(
            tts: KoreanTTSService(),
            soundShiftCards: payload.soundShiftCards,
            noRomanizationActive: false,
            onEarnXP: { _ in },
            onRecordMastery: { _, _ in}
        )
        .padding(16)
    }
    .background(HangulGOColor.paper100)
}
