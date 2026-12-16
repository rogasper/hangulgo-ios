import SwiftUI

struct StudyMode2EarDrillView: View{
    let tts: KoreanTTSService
    let profiles: [HvptProfileSeed]
    let drills: [MinimalPairDrillSeed]
    let noRomanizationActive: Bool
    let onEarnXP: (Int) -> Void
    
    @State private var hvptProfileIdx: Int = 0
    @State private var drillIdx: Int = 0
    @State private var pickedOptionIdx: Int? = nil
    
    private var activeProfile: HvptProfileSeed{
        guard !profiles.isEmpty else {
            return HvptProfileSeed(id: "v1", label: "Suara 1 (Pria  · Pitch 0.92)", shortLabel: "Suara 1", pitch: 0.92, rate: 0.95)
        }
        return profiles[hvptProfileIdx % profiles.count]
    }
    
    private var currentDrill: MinimalPairDrillSeed? {
        guard !drills.isEmpty else {
            return nil
        }
        return drills[drillIdx % drills.count]
    }
    
    var body: some View {
        if let drill = currentDrill{
            VStack(alignment: .leading, spacing: 14){
                HStack{
                    Text(drill.category)
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(HangulGOColor.paper50)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(HangulGOColor.popViolet)
                        .clipShape(Capsule())
                    Spacer()
                    
                    Text("Drill \((drillIdx % drills.count) + 1)/\(drills.count)")
                        .font(.system(size: 12, weight: .heavy, design: .monospaced))
                        .foregroundStyle(HangulGOColor.onyx800)
                }
                
                // Multi-speaker HVPT Switcher
                ScrollView(.horizontal, showsIndicators: false){
                    HStack(spacing: 6){
                        ForEach(Array(profiles.enumerated()), id: \.element.id){
                            idx, profile in
                            let active = idx == (hvptProfileIdx % max(1, profiles.count))
                            Button {
                                hvptProfileIdx = idx
                            } label: {
                                Text(profile.shortLabel)
                                    .font(.system(size: 10, weight: .heavy))
                                    .foregroundStyle(active ? HangulGOColor.onyx800 : HangulGOColor.slate500)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(active ? HangulGOColor.volt500 : HangulGOColor.paper100)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }
                }
                // Audio Stage
                VStack(spacing: 12) {
                    HStack(spacing: 6) {
                        AnimatedWaveformIcon(isAnimating: tts.isSpeaking, size: 15, color: HangulGOColor.volt400)
                        Text("HVPT MULTI-VOICE · \(activeProfile.label)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(HangulGOColor.volt400)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(HangulGOColor.paper50.opacity(0.1))
                    .clipShape(Capsule())
                    
                    HStack(spacing: 10) {
                        Button {
                            tts.speak(
                                drill.audioWord,
                                rate: Float(activeProfile.rate),
                                pitch: Float(activeProfile.pitch),
                                voiceIndex: hvptProfileIdx
                            )
                        } label: {
                            HStack(spacing: 6) {
                                HangulGOIcon(kind: .speaker, size: 15, color: HangulGOColor.onyx800)
                                Text("Putar Audio")
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.onyx800)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(HangulGOColor.volt500)
                            .clipShape(Capsule())
                            .shadow(color: HangulGOColor.volt500.opacity(0.35), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(NeoPressButtonStyle())
                        
                        Button {
                            tts.speak(
                                drill.audioWord,
                                rate: 0.65,
                                pitch: Float(activeProfile.pitch),
                                voiceIndex: hvptProfileIdx
                            )
                        } label: {
                            HStack(spacing: 5) {
                                HangulGOIcon(kind: .turtle, size: 14, color: HangulGOColor.volt400)
                                Text("0.65x")
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.paper50)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(HangulGOColor.onyx700)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                    
                    Text(drill.prompt)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(HangulGOColor.slate200)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(HangulGOColor.onyx800)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                
                // 2-Column Minimal Pair Options
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(Array(drill.options.enumerated()), id: \.offset) { idx, opt in optionCard(option: opt, index: idx, drill: drill)
                    }
                }
                
                // Explicit Phonetic Articulation Feedback
                if let pickedIdx = pickedOptionIdx, pickedIdx < drill.options.count {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("PENJELASAN FONETIK EKSPLISIT (g = 0.94)")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.volt400)
                        
                        Text(drill.options[pickedIdx].articulation)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(HangulGOColor.slate200)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Button {
                            drillIdx = (drillIdx + 1) % drills.count
                            pickedOptionIdx = nil
                        } label: {
                            HStack(spacing: 6) {
                                Text("Lanjut Soal")
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                HangulGOIcon(kind: .arrowRight, size: 14, color: HangulGOColor.onyx800)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(HangulGOColor.volt500)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                    .padding(14)
                    .background(HangulGOColor.onyx800)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(16)
            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
        }
    }
    
    private func optionCard(option: MinimalPairOptionSeed, index: Int, drill: MinimalPairDrillSeed) -> some View {
        let answered = pickedOptionIdx != nil
        let isPicked = pickedOptionIdx == index
        
        let fillColor: Color = {
            guard answered else { return HangulGOColor.paper100 }
            if option.correct { return HangulGOColor.volt500 }
            if isPicked { return HangulGOColor.popCoral }
            return HangulGOColor.paper100.opacity(0.55)
        }()
        
        let borderColor: Color = {
            guard answered else { return HangulGOColor.onyx800 }
            if option.correct || isPicked { return HangulGOColor.onyx800 }
            return HangulGOColor.slate300
        }()
        
        let foregroundColor: Color = {
            guard answered else { return HangulGOColor.onyx800 }
            if option.correct { return HangulGOColor.onyx800 }
            if isPicked { return HangulGOColor.paper50 }
            return HangulGOColor.slate400
        }()
        
        return Button {
            guard pickedOptionIdx == nil else { return }
            pickedOptionIdx = index
            if option.correct{
                onEarnXP(20)
            }
        } label: {
            VStack(spacing: 6) {
                HStack {
                    Spacer()
                    if answered {
                        if option.correct {
                            HangulGOIcon(kind: .check, size: 12, color: HangulGOColor.volt400)
                                .frame(width: 24, height: 24)
                                .background(HangulGOColor.onyx800)
                                .clipShape(Circle())
                        } else if isPicked {
                            HangulGOIcon(kind: .close, size: 12, color: HangulGOColor.paper50)
                                .frame(width: 24, height: 24)
                                .background(HangulGOColor.onyx800)
                                .clipShape(Circle())
                        } else {
                            Color.clear.frame(width: 24, height: 24)
                        }
                    } else {
                        Color.clear.frame(width: 24, height: 24)
                    }
                }
                Text(option.hangul)
                    .font(.system(size: 28, weight: .black))
                    .foregroundStyle(foregroundColor)
                    
                PeekableRomanizationText(text: option.rom, noRomanizationActive: answered ? false : noRomanizationActive,
                     font: .system(size: 10, weight: .bold, design: .monospaced),
                     color: foregroundColor.opacity(0.85),
                    showUnderlineWhenActive: false
                    )
            }
            .frame(maxWidth: .infinity, minHeight: 118)
            .padding(12)
            .neoStickerCard(
                fill: fillColor,
                borderColor: borderColor,
                cornerRadius: 18,
                shadow: (answered && option.correct) ? .small : .small
            )
        }
        .disabled(answered)
        .buttonStyle(NeoPressButtonStyle())
    }
}

#Preview {
    let payload = try! SeedRepository.loadPayload()
    
    ScrollView {
        StudyMode2EarDrillView(
            tts: KoreanTTSService(),
            profiles: payload.hvptProfiles,
            drills: payload.minimalPairDrills,
            noRomanizationActive: false,
            onEarnXP: { _ in }
        )
        .padding(16)
    }
    .background(HangulGOColor.paper100)
}
