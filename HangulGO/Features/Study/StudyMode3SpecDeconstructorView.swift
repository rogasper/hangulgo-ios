import SwiftUI

private struct ChipFlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > 0 && currentX + size.width > maxWidth {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + rowHeight)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > bounds.minX && currentX + size.width > bounds.maxX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

struct StudyMode3SpecDeconstructorView: View {
    let tts: KoreanTTSService
    let specs: [SpecSentenceSeed]
    let noRomanizationActive: Bool
    let onEarnXP: (Int) -> Void
    
    @State private var specIdx: Int = 0
    @State private var chunkIdx: Int = 1
    @State private var fadingStage: Int = 1
    @State private var clozePicked: String? = nil
    @State private var rewardedClozeSpecs: Set<String> = []
    
    private var activeSpec: SpecSentenceSeed? {
        guard !specs.isEmpty else { return nil }
        return specs[specIdx % specs.count]
    }
    
    var body: some View {
        if let spec = activeSpec {
            let safeChunkIdx = min(max(0, chunkIdx), max(0, spec.chunks.count - 1))
            let activeChunk = spec.chunks.isEmpty ? nil : spec.chunks[safeChunkIdx]
            
            VStack(alignment: .leading, spacing: 14) {
                // Spec switcher + Coverage badge
                HStack(spacing: 8) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Array(specs.enumerated()), id: \.element.id) { idx, _ in
                                let active = idx == (specIdx % specs.count)
                                Button {
                                    specIdx = idx
                                    chunkIdx = 0
                                    clozePicked = nil
                                } label: {
                                    Text("Spec #\(idx + 1)")
                                        .font(.system(size: 10, weight: .heavy))
                                        .foregroundStyle(active ? HangulGOColor.volt400 : HangulGOColor.onyx800)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 2))
                                }
                                .buttonStyle(NeoPressButtonStyle())
                            }
                        }
                    }
                    
                    Text("Coverage \(spec.coveragePct)%")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(HangulGOColor.volt500)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
                }
                
                HStack(spacing: 4) {
                    fadingButton(stage: 1, title: "1. Worked Ex")
                    fadingButton(stage: 2, title: "2. Cloze Fading")
                    fadingButton(stage: 3, title: "3. Raw Spec")
                }
                .padding(4)
                .background(HangulGOColor.paper200)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
                
                // Spec Tittle + Full Audio Button
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(spec.title)
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                        Text(spec.endpoint)
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(HangulGOColor.slate500)
                    }
                    Spacer()
                    Button {
                        let sentence = spec.chunks.map(\.ko).joined(separator: " ")
                        tts.speak(sentence, rate: 0.92, pitch: 1.0)
                    } label: {
                        HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.onyx800)
                            .frame(width: 34, height: 34)
                            .background(HangulGOColor.volt500)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: 2))
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
                
                // Syntax Chunk Chips
                ChipFlowLayout(spacing: 8){
                    ForEach(Array(spec.chunks.enumerated()), id: \.offset){ idx, chunk in
                        let selected = idx == safeChunkIdx
                        let isClozeBlank = fadingStage == 2 && idx == spec.clozeIdx
                        let displayKo = isClozeBlank ? (clozePicked ?? "[ Pilih Partikel ]") : chunk.ko
                        
                        Button {
                            chunkIdx = idx
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(displayKo)
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                
                                if fadingStage != 3 {
                                    Text(chunk.roleLabel.uppercased())
                                        .font(.system(size: 8, weight: .heavy))
                                        .foregroundStyle(HangulGOColor.onyx800.opacity(0.85))
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(roleColor(for: chunk.role))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(selected ? HangulGOColor.popViolet : HangulGOColor.onyx800, lineWidth: selected ? 3 : 2))
                            .scaleEffect(selected ? 1.03 : 1.0)
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
                if fadingStage == 2 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("LENGKAPI PARTIKEL SINTAKSIS YANG TEPAT:")
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                        
                        HStack(spacing: 6) {
                            let correctOpt = spec.chunks.indices.contains(spec.clozeIdx) ? spec.chunks[spec.clozeIdx].ko : ""
                            ForEach(spec.clozeOptions, id: \.self) { opt in
                                let picked = clozePicked == opt
                                let isRight = opt == correctOpt
                                let fill: Color = {
                                    guard picked else { return HangulGOColor.paper50 }
                                    return isRight ? HangulGOColor.volt500 : HangulGOColor.popCoral
                                }()
                                let textColor: Color = (picked && !isRight) ? HangulGOColor.paper50 : HangulGOColor.onyx800
                                
                                Button {
                                    clozePicked = opt
                                    if isRight && !rewardedClozeSpecs.contains(spec.id) {
                                        rewardedClozeSpecs.insert(spec.id)
                                        onEarnXP(25)
                                    }
                                } label: {
                                    Text(opt)
                                        .font(.system(size: 13, weight: .heavy))
                                        .foregroundStyle(textColor)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(fill)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))
                                }
                                .buttonStyle(NeoPressButtonStyle())
                            }
                        }
                    }
                    .padding(12)
                    .background(HangulGOColor.volt300.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))
                }
                
                // Inspector Panel
                if let chunk = activeChunk {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(chunk.roleLabel)
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(HangulGOColor.volt500)
                                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                            
                            Spacer()
                            
                            PeekableRomanizationText(
                                text: "[\(chunk.rom)]",
                                noRomanizationActive: noRomanizationActive,
                                font: .system(size: 11, weight: .bold, design: .monospaced),
                                color: HangulGOColor.popSky
                            )
                        }
                        
                        Text(chunk.ko)
                            .font(.system(size: 19, weight: .black))
                            .foregroundStyle(HangulGOColor.volt400)
                        
                        Text(chunk.meaningId)
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(HangulGOColor.paper50)
                        
                        Divider()
                            .overlay(HangulGOColor.paper50.opacity(0.15))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Partikel / Tata Bahasa: ")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(HangulGOColor.volt400)
                            + Text(chunk.particleRule)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(HangulGOColor.slate300)
                            
                            Text("Aturan Batchim: ")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(HangulGOColor.popSky)
                            + Text(chunk.batchimNote)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(HangulGOColor.slate300)
                        }
                    }
                    .padding(14)
                    .background(HangulGOColor.onyx800)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                
                // Full Sentence Translation
                (
                    Text("Terjemahan Kalimat: ")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                    + Text(spec.translationId)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HangulGOColor.onyx800)
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(HangulGOColor.paper100)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(HangulGOColor.slate200, lineWidth: 1))
            }
            .padding(16)
            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
        } else {
            EmptyView()
        }
    }
    
    private func fadingButton(stage: Int, title: String) -> some View {
        let active = fadingStage == stage
        return Button {
            fadingStage = stage
            clozePicked = nil
        } label: {
            Text(title)
                .font(.system(size: 9, weight: .heavy))
                .foregroundStyle(active ? HangulGOColor.volt400 : HangulGOColor.onyx800)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(active ? HangulGOColor.onyx800 : Color.clear)
                .clipShape(Capsule())
        }
        .buttonStyle(NeoPressButtonStyle())
    }
    
    private func roleColor(for role: String) -> Color {
        if fadingStage == 3 {
            return HangulGOColor.paper100
        }
        switch role {
        case "topic":
            return HangulGOColor.popSky.opacity(0.25)
        case "object":
            return HangulGOColor.popViolet.opacity(0.22)
        case "condition":
            return HangulGOColor.volt400
        default:
            return HangulGOColor.popCoral.opacity(0.25)
        }
    }
}

#Preview {
    let payload = try! SeedRepository.loadPayload()
    
    ScrollView {
        StudyMode3SpecDeconstructorView(
            tts: KoreanTTSService(),
            specs: payload.specSentences,
            noRomanizationActive: false,
            onEarnXP: { _ in}
        )
        .padding(16)
    }
    .background(HangulGOColor.paper100)
}
