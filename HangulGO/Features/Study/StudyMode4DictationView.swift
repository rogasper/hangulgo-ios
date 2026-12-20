import SwiftUI

private enum DictationCheckState {
    case idle
    case correct
    case wrong
}


struct StudyMode4DictationView: View {
    let tts: KoreanTTSService
    let items: [DictationItemSeed]
    let onEarnXP: (Int) -> Void
    let onReviewWordWithFSRS: (String) -> Void
    
    @State private var dictIdx: Int = 0
    @State private var dictJamos: [String] = []
    @State private var showHint: Bool = false
    @State private var checkState: DictationCheckState = .idle
    
    private var currentItem: DictationItemSeed? {
        guard !items.isEmpty else { return nil }
        return items[dictIdx % items.count]
    }
    
    var body: some View {
        if let item = currentItem {
            let composedBlocks = HangulEngine.composeJamoSequence(dictJamos)
            let userWord = composedBlocks.joined()
            let targetLength = max(1, item.targetWord.count)
            
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(item.domainBlock)
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(HangulGOColor.paper50)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(HangulGOColor.popCoral)
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Text("Kata \((dictIdx % items.count) + 1)/\(items.count)")
                        .font(.system(size: 12, weight: .heavy, design: .monospaced))
                        .foregroundStyle(HangulGOColor.onyx800)
                }
                // Audio Prompt Card
                VStack(spacing: 10) {
                    Text("BLOCKED DOMAIN DICTATION · SUSUN HANGUL:")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(HangulGOColor.slate300)
                    
                    Text(item.meaningId)
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundStyle(HangulGOColor.volt400)
                    
                    HStack(spacing: 8) {
                        Button {
                            tts.speak(item.targetWord, rate: 0.9, pitch: 1.0)
                        } label: {
                            HStack(spacing: 6) {
                                HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.onyx800)
                                
                                Text("Dengar Audio")
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.onyx800)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(HangulGOColor.volt500)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(NeoPressButtonStyle())
                        
                        Button {
                            showHint.toggle()
                        } label: {
                            HStack(spacing: 5) {
                                HangulGOIcon(kind: .lightbulb, size: 14, color: HangulGOColor.volt400)
                                
                                Text("Petunjuk")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(HangulGOColor.paper50)
                            }
                            .padding(.horizontal, 13)
                            .padding(.vertical, 9)
                            .background(HangulGOColor.onyx700)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                    
                    if showHint {
                        Text(item.hint)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(HangulGOColor.popSky)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .frame(maxWidth: .infinity)
                            .background(HangulGOColor.onyx900)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(HangulGOColor.onyx800)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                
                // Live Syllable Block Slots
                VStack(spacing: 10) {
                    HStack {
                        Text("Slot Blok Suku Kata (\(targetLength) Blok)")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.slate500)
                        Spacer()
                        Button {
                            guard checkState != .correct, !dictJamos.isEmpty else { return }
                            dictJamos.removeLast()
                            checkState = .idle
                        } label: {
                            HStack(spacing: 4) {
                                HangulGOIcon(kind: .backspace, size: 13, color: HangulGOColor.onyx800)
                                Text("Hapus")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(HangulGOColor.onyx800)
                            }
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(HangulGOColor.paper200)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                    
                    HStack(spacing: 12) {
                        ForEach(0 ..< targetLength, id: \.self){ slotIdx in
                            let block = slotIdx < composedBlocks.count ? composedBlocks[slotIdx] : ""
                            let slotFill: Color = {
                                switch checkState {
                                case .idle:
                                    return HangulGOColor.paper100
                                case .correct:
                                    return HangulGOColor.volt500
                                case .wrong:
                                    return HangulGOColor.popCoral.opacity(0.16)
                                }
                            }()
                            let slotBorder: Color = checkState == .wrong ? HangulGOColor.popCoral : HangulGOColor.onyx800
                            let slotTextColor: Color = {
                                if block.isEmpty { return HangulGOColor.slate300 }
                                return checkState == .wrong ? HangulGOColor.popCoral : HangulGOColor.onyx800
                            }()
                            
                            Text(block.isEmpty ? "?" : block)
                                .font(.system(size: block.isEmpty ? 18 : 30, weight: .black))
                                .foregroundStyle(slotTextColor)
                                .frame(width: 64, height: 64)
                                .background(slotFill)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(slotBorder, lineWidth: 2))
                        }
                    }
                    .padding(.vertical, 4)
                }
                // Jamo Tile Pad
                VStack(alignment: .leading, spacing: 6) {
                    Text("KETUK UBIN JAMO (HURUF DASAR)")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.slate500)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 6) {
                        ForEach(Array(item.jamoPool.enumerated()), id: \.offset) {
                            _, jamo in
                            Button {
                                guard checkState != .correct, dictJamos.count < 9 else { return }
                                dictJamos.append(jamo)
                                checkState = .idle
                            } label: {
                                Text(jamo)
                                    .font(.system(size: 17, weight: .black))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .neoStickerCard(fill: HangulGOColor.paper100, cornerRadius: 12, shadow: .small)
                            }
                            .disabled(checkState == .correct)
                            .buttonStyle(NeoPressButtonStyle())
                        }
                        
                        Button {
                            dictJamos.removeAll()
                            checkState = .idle
                        } label: {
                            Text("Reset")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(HangulGOColor.paper50)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .padding(.vertical, 9)
                                .background(HangulGOColor.onyx800)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
                
                // Validation / Celebration Footer
                if checkState == .correct {
                    HStack(spacing: 10) {
                        HangulGOIcon(kind: .check, size: 15, color: HangulGOColor.onyx800)
                            .frame(width: 30, height: 30)
                            .background(HangulGOColor.volt500)
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Benar! +35 XP")
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundStyle(HangulGOColor.volt400)
                            Text("\(item.targetWord) = \(item.meaningId)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(HangulGOColor.slate300)
                        }
                        
                        Spacer()
                        
                        Button {
                            dictIdx = (dictIdx + 1) % items.count
                            dictJamos = []
                            showHint = false
                            checkState = .idle
                        } label: {
                            Text("Lanjut")
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(HangulGOColor.volt500)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                    .padding(12)
                    .background(HangulGOColor.onyx800)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    
                } else {
                    let hasInput = !userWord.isEmpty
                    Button {
                        if userWord == item.targetWord {
                            checkState = .correct
                            tts.speak(item.targetWord, rate: 0.95, pitch: 1.0)
                            onEarnXP(35)
                            onReviewWordWithFSRS(item.targetWord)
                        } else {
                            checkState = .wrong
                        }
                    } label: {
                        Text(checkState == .wrong ? "Belum Pas — Periksa Susunan Huruf" : "Periksa Jawaban")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(hasInput ? HangulGOColor.onyx800 : HangulGOColor.slate400)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .neoStickerPill(
                                fill: hasInput ? HangulGOColor.volt500 : HangulGOColor.paper200,
                                borderColor: hasInput ? HangulGOColor.onyx800 : HangulGOColor.slate300,
                                borderWidth: 2,
                                shadow: hasInput ? .small : nil
                            )
                    }
                    .disabled(!hasInput)
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
            .padding(16)
            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
        } else {
            EmptyView()
        }
    }
}

#Preview {
    let payload = try! SeedRepository.loadPayload()
    
    ScrollView {
        StudyMode4DictationView(
            tts: KoreanTTSService(),
            items: payload.dictationItems,
            onEarnXP: { _ in},
            onReviewWordWithFSRS: { _ in }
        )
        .padding(16)
    }
    .background(HangulGOColor.paper100)
}
