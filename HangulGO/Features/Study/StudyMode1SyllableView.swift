import SwiftUI

private enum Mode1SubTab: String, CaseIterable, Identifiable {
    case write = "Huruf & Tulis"
    case build = "Rakit Blok"
    case shift = "Geser Bunyi"

    var id: String { rawValue }
}

private enum PracticeGroup: String, CaseIterable, Identifiable {
    case consonantBasic = "Konsonan 14"
    case consonantDouble = "Ganda 5"
    case vowelBasic = "Vokal 10"
    case vowelCompound = "Gabungan 11"
    case assembled = "Blok Rakitan"

    var id: String { rawValue }
}

private struct PracticeGlyphItem: Identifiable {
    let glyph: String
    let speakText: String
    let rom: String
    let subtitle: String

    var id: String { glyph }
}

struct StudyMode1SyllableView: View {
    let tts: KoreanTTSService
    let soundShiftCards: [SoundShiftCardSeed]
    let writingProgress: [String: WritingProgressEntity]
    let noRomanizationActive: Bool
    let onEarnXP: (Int) -> Void
    let onRecordMastery: (String, Bool) -> Void
    let onRecordWritingStep: (String) -> Void
    let onResetWritingGlyph: (String) -> Void

    @State private var activeSubTab: Mode1SubTab = .write

    // Block Builder state
    @State private var selInitial: String = "ㅎ"
    @State private var selVowel: String = "ㅗ"
    @State private var selBatchim: String = "ㄱ"
    @State private var consonantTab: ConsonantGroup = .basic
    @State private var vowelTab: VowelGroup = .basic
    @State private var batchimTab: BatchimGroup = .common

    // Memorize & Write state (with 3x Progressive Fading target + Ulangi reset)
    @State private var practiceGroup: PracticeGroup = .consonantBasic
    @State private var practiceIdx: Int = 0
    @State private var drawnStrokes: [[CGPoint]] = []
    @State private var showGuide: Bool = true
    @State private var showStrokeOrder: Bool = true
    @State private var evalResult: StrokeEvalResult? = nil
    @State private var toastDismissTask: Task<Void, Never>? = nil

    // Sound shift state
    @State private var selectedShiftId: String = "hwagin"
    @State private var pickedShiftChoice: String? = nil
    @State private var rewardedShiftIds: Set<String> = []
    @State private var arrowPulse: Bool = false

    private let canvasSize: CGFloat = 236

    private var assembled: String {
        HangulEngine.assembleSyllable(initial: selInitial, vowel: selVowel, batchim: selBatchim)
    }

    private var assembledRom: String {
        HangulEngine.romanize(initial: selInitial, vowel: selVowel, batchim: selBatchim)
    }

    private var activeVowel: VowelOption {
        HangulEngine.vowels.first(where: { $0.glyph == selVowel }) ?? HangulEngine.vowels[0]
    }

    private var activeBatchim: BatchimOption {
        HangulEngine.batchims.first(where: { $0.glyph == selBatchim }) ?? HangulEngine.batchims[0]
    }

    private var activeShift: SoundShiftCardSeed? {
        soundShiftCards.first(where: { $0.id == selectedShiftId }) ?? soundShiftCards.first
    }

    private var practiceItems: [PracticeGlyphItem] {
        switch practiceGroup {
        case .consonantBasic:
            return HangulEngine.initialConsonants.filter { $0.group == .basic }.map {
                PracticeGlyphItem(
                    glyph: $0.glyph,
                    speakText: HangulEngine.assembleSyllable(initial: $0.glyph, vowel: "ㅏ"),
                    rom: $0.rom,
                    subtitle: "Konsonan dasar · bunyi awal \($0.hint)"
                )
            }
        case .consonantDouble:
            return HangulEngine.initialConsonants.filter { $0.group == .double }.map {
                PracticeGlyphItem(
                    glyph: $0.glyph,
                    speakText: HangulEngine.assembleSyllable(initial: $0.glyph, vowel: "ㅏ"),
                    rom: $0.rom,
                    subtitle: "Konsonan ganda (tense) · tekanan tegas"
                )
            }
        case .vowelBasic:
            return HangulEngine.vowels.filter { $0.group == .basic }.map {
                PracticeGlyphItem(
                    glyph: $0.glyph,
                    speakText: HangulEngine.assembleSyllable(initial: "ㅇ", vowel: $0.glyph),
                    rom: $0.rom,
                    subtitle: "Vokal dasar · posisi \($0.orient)"
                )
            }
        case .vowelCompound:
            return HangulEngine.vowels.filter { $0.group == .compound }.map {
                PracticeGlyphItem(
                    glyph: $0.glyph,
                    speakText: HangulEngine.assembleSyllable(initial: "ㅇ", vowel: $0.glyph),
                    rom: $0.rom,
                    subtitle: "Vokal gabungan · posisi \($0.orient)"
                )
            }
        case .assembled:
            return [
                PracticeGlyphItem(
                    glyph: assembled,
                    speakText: assembled,
                    rom: assembledRom,
                    subtitle: "Blok rakitan: \(selInitial) + \(selVowel)\(selBatchim.isEmpty ? "" : " + \(selBatchim)")"
                )
            ]
        }
    }

    private var safePracticeIdx: Int {
        min(max(0, practiceIdx), max(0, practiceItems.count - 1))
    }

    private var currentPractice: PracticeGlyphItem {
        practiceItems[safePracticeIdx]
    }

    private var guidedStrokes: [GuidedStroke] {
        HangulStrokeGuide.strokes(for: currentPractice.glyph)
    }

    private var currentReps: Int {
        min(max(0, writingProgress[currentPractice.glyph]?.repCount ?? 0), 3)
    }

    private var isCurrentMastered: Bool {
        currentReps >= 3
    }

    var body: some View {
        VStack(spacing: 16) {
            // Calm Minimal 3-way Sub-Tab Switcher
            HStack(spacing: 4) {
                ForEach(Mode1SubTab.allCases) { tab in
                    let active = activeSubTab == tab
                    Button {
                        activeSubTab = tab
                    } label: {
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: active ? .bold : .medium))
                            .foregroundStyle(active ? HangulGOColor.onyx800 : HangulGOColor.slate500)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(active ? HangulGOColor.paper50 : Color.clear)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
            .padding(4)
            .background(HangulGOColor.paper200)
            .clipShape(Capsule())

            switch activeSubTab {
            case .write:
                memorizeAndWriteSection
            case .build:
                blockBuilderCard
            case .shift:
                if let shift = activeShift {
                    soundShiftCard(shift)
                }
            }
        }
        .onAppear {
            syncGuidesForCurrentStage()
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                arrowPulse = true
            }
        }
        .onChange(of: currentPractice.glyph) { _, _ in
            syncGuidesForCurrentStage()
        }
        .onChange(of: currentReps) { _, _ in
            syncGuidesForCurrentStage()
        }
    }

    private func syncGuidesForCurrentStage() {
        let hasGuided = !guidedStrokes.isEmpty
        switch currentReps {
        case 0:
            showGuide = true
            showStrokeOrder = hasGuided
        case 1:
            showGuide = !hasGuided
            showStrokeOrder = hasGuided
        default:
            showGuide = false
            showStrokeOrder = false
        }
    }

    private func resetCanvas() {
        toastDismissTask?.cancel()
        drawnStrokes = []
        evalResult = nil
    }

    private func showToast(_ result: StrokeEvalResult) {
        toastDismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) {
            evalResult = result
        }
        toastDismissTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.18)) {
                evalResult = nil
            }
        }
    }

    // MARK: - Sub-Tab 1: Huruf & Tulis (Level 1 + Level 2 + 3x Progressive Fading)

    private var memorizeAndWriteSection: some View {
        VStack(spacing: 14) {
            // Group selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(PracticeGroup.allCases) { group in
                        let active = practiceGroup == group
                        Button {
                            practiceGroup = group
                            practiceIdx = 0
                            resetCanvas()
                        } label: {
                            Text(group.rawValue)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.slate500)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper50)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }

            // 1-by-1 character strip
            if practiceItems.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(practiceItems.enumerated()), id: \.element.id) { idx, item in
                            let active = idx == safePracticeIdx
                            let done = (writingProgress[item.glyph]?.repCount ?? 0) >= 3
                            Button {
                                practiceIdx = idx
                                resetCanvas()
                            } label: {
                                Text(item.glyph)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                                    .frame(width: 38, height: 38)
                                    .background(active ? HangulGOColor.onyx800 : (done ? HangulGOColor.volt500.opacity(0.35) : HangulGOColor.paper50))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }
                }
            }

            // Main Drawing Card
            VStack(spacing: 14) {
                // Header info + Speak
                HStack(spacing: 12) {
                    Text(currentPractice.glyph)
                        .font(.system(size: 26, weight: .black))
                        .foregroundStyle(HangulGOColor.volt400)
                        .frame(width: 48, height: 48)
                        .background(HangulGOColor.onyx800)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(practiceItems.count > 1 ? "\(safePracticeIdx + 1) / \(practiceItems.count)" : "Blok Rakitan")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(HangulGOColor.onyx800)

                            PeekableRomanizationText(
                                text: "[\(currentPractice.rom)]",
                                noRomanizationActive: noRomanizationActive,
                                font: .system(size: 11, weight: .semibold, design: .monospaced),
                                color: HangulGOColor.popViolet
                            )
                        }

                        Text(currentPractice.subtitle)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(HangulGOColor.slate500)

                        if !guidedStrokes.isEmpty {
                            Text("\(guidedStrokes.count) goresan standar (kiri→kanan, atas→bawah)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(HangulGOColor.slate400)
                        }
                    }

                    Spacer(minLength: 4)

                    Button {
                        tts.speak(currentPractice.speakText, rate: 0.9, pitch: 1.0)
                    } label: {
                        Group {
                            if tts.isSpeaking {
                                AnimatedWaveformIcon(isAnimating: true, size: 15, color: HangulGOColor.onyx800)
                            } else {
                                HangulGOIcon(kind: .speaker, size: 15, color: HangulGOColor.onyx800)
                            }
                        }
                        .frame(width: 38, height: 38)
                        .background(HangulGOColor.paper100)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(HangulGOColor.slate200, lineWidth: 1))
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }

                // 3x Progressive Fading Target Bar + Ulangi button
                VStack(spacing: 6) {
                    HStack {
                        Text(targetStageTitle)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(isCurrentMastered ? HangulGOColor.onyx800 : HangulGOColor.slate500)

                        Spacer()

                        HStack(spacing: 8) {
                            if currentReps > 0 {
                                Button {
                                    onResetWritingGlyph(currentPractice.glyph)
                                    resetCanvas()
                                } label: {
                                    Text("Ulangi")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(HangulGOColor.slate500)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 3)
                                        .background(HangulGOColor.paper100)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                                }
                                .buttonStyle(NeoPressButtonStyle())
                            }

                            Text("\(currentReps) / 3")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(HangulGOColor.onyx800)
                        }
                    }

                    HStack(spacing: 6) {
                        ForEach(1...3, id: \.self) { step in
                            Capsule()
                                .fill(isCurrentMastered ? HangulGOColor.volt500 : (currentReps >= step ? HangulGOColor.onyx800 : HangulGOColor.paper200))
                                .frame(height: 5)
                        }
                    }
                }

                // Touchscreen Drawing Canvas + Floating Feedback Toast (zero layout shift)
                ZStack(alignment: .top) {
                    HangulDrawingCanvasView(
                        glyph: currentPractice.glyph,
                        strokes: drawnStrokes,
                        guidedStrokes: guidedStrokes,
                        showGuide: showGuide,
                        showStrokeOrder: showStrokeOrder,
                        onAddStroke: { stroke in
                            drawnStrokes.append(stroke)
                            toastDismissTask?.cancel()
                            evalResult = nil
                        },
                        canvasSize: canvasSize
                    )

                    if let result = evalResult {
                        HStack(spacing: 6) {
                            if result.passed {
                                HangulGOIcon(kind: .check, size: 13, color: HangulGOColor.volt400)
                            }
                            Text(result.passed && isCurrentMastered
                                 ? "Hafal 3/3! +15 XP"
                                 : (result.passed ? "Bagus \(result.scorePct)% · lanjut \(currentReps + 1)/3" : "Coba lagi (\(result.scorePct)%)"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(result.passed ? HangulGOColor.volt400 : HangulGOColor.paper50)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7)
                        .background(result.passed ? HangulGOColor.onyx800 : HangulGOColor.popCoral)
                        .clipShape(Capsule())
                        .shadow(color: HangulGOColor.onyx800.opacity(0.18), radius: 8, x: 0, y: 4)
                        .padding(.top, 10)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .allowsHitTesting(false)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: evalResult)

                // Canvas Controls
                HStack(spacing: 6) {
                    canvasPill(label: "Undo", active: false, enabled: !drawnStrokes.isEmpty) {
                        if !drawnStrokes.isEmpty {
                            drawnStrokes.removeLast()
                            evalResult = nil
                        }
                    }
                    canvasPill(label: "Hapus", active: false, enabled: !drawnStrokes.isEmpty) {
                        resetCanvas()
                    }
                    canvasPill(label: showGuide ? "Panduan ON" : "Panduan OFF", active: showGuide, enabled: true) {
                        showGuide.toggle()
                    }
                    if !guidedStrokes.isEmpty {
                        canvasPill(label: showStrokeOrder ? "Urutan ON" : "Urutan OFF", active: showStrokeOrder, enabled: true) {
                            showStrokeOrder.toggle()
                        }
                    }
                }

                // Primary CTA + Previous / Next Navigation
                HStack(spacing: 8) {
                    if practiceItems.count > 1 {
                        Button {
                            practiceIdx = (safePracticeIdx - 1 + practiceItems.count) % practiceItems.count
                            resetCanvas()
                        } label: {
                            Text("←")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(HangulGOColor.paper100)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }

                    let hasInk = !drawnStrokes.isEmpty
                    let showNextPrimary = isCurrentMastered && !hasInk && practiceItems.count > 1
                    Button {
                        if showNextPrimary {
                            practiceIdx = (safePracticeIdx + 1) % practiceItems.count
                            resetCanvas()
                        } else {
                            let res = HangulStrokeEvaluator.evaluate(
                                glyph: currentPractice.glyph,
                                strokes: drawnStrokes,
                                canvasSize: canvasSize
                            )
                            onRecordMastery(currentPractice.glyph, res.passed)
                            if res.passed {
                                tts.speak(currentPractice.speakText, rate: 0.9, pitch: 1.0)
                                onRecordWritingStep(currentPractice.glyph)
                                drawnStrokes = []
                            }
                            showToast(res)
                        }
                    } label: {
                        Text(showNextPrimary ? "Huruf Berikutnya →" : "Periksa Tulisan")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle((hasInk || showNextPrimary) ? HangulGOColor.onyx800 : HangulGOColor.slate400)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background((hasInk || showNextPrimary) ? HangulGOColor.volt500 : HangulGOColor.paper200)
                            .clipShape(Capsule())
                    }
                    .disabled(!hasInk && !showNextPrimary)
                    .buttonStyle(NeoPressButtonStyle())

                    if practiceItems.count > 1 {
                        Button {
                            practiceIdx = (safePracticeIdx + 1) % practiceItems.count
                            resetCanvas()
                        } label: {
                            Text("→")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(HangulGOColor.paper50)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(HangulGOColor.onyx800)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }
            .padding(18)
            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 22, shadow: .small)
        }
    }

    private var targetStageTitle: String {
        switch currentReps {
        case 0: return "Target 1/3 · Ikuti panduan"
        case 1: return "Target 2/3 · Ingat bentuk"
        case 2: return "Target 3/3 · Tes ingatan polos"
        default: return "Selesai 3/3 · Huruf hafal!"
        }
    }

    private func resultSubtitle(_ result: StrokeEvalResult) -> String {
        if result.passed && isCurrentMastered {
            return "Kamu sudah bisa menulis \(currentPractice.glyph) tanpa panduan."
        }
        if result.passed && currentReps == 1 {
            return "Sekarang coba tulis lagi dengan panduan lebih tipis."
        }
        if result.passed && currentReps == 2 {
            return "Terakhir! Coba tulis di kanvas polos dari ingatan."
        }
        return "Ikuti garis panduan atau perbesar goresan di tengah kotak."
    }

    private func canvasPill(label: String, active: Bool, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(!enabled ? HangulGOColor.slate300 : (active ? HangulGOColor.paper50 : HangulGOColor.slate500))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
        }
        .disabled(!enabled)
        .buttonStyle(NeoPressButtonStyle())
    }

    // MARK: - Sub-Tab 2: Rakit Blok (100% Modern Hangul)

    private var blockBuilderCard: some View {
        let visibleConsonants = HangulEngine.initialConsonants.filter { $0.group == consonantTab }
        let visibleVowels = HangulEngine.vowels.filter { $0.group == vowelTab }
        let visibleBatchims = HangulEngine.batchims.filter { $0.group == batchimTab }

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Perakit Suku Kata")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("19 konsonan · 21 vokal · 27 batchim")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate500)
                }

                HStack(spacing: 8) {
                    Button {
                        practiceGroup = .assembled
                        practiceIdx = 0
                        resetCanvas()
                        activeSubTab = .write
                    } label: {
                        Text("Latih Tulis")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(HangulGOColor.onyx800)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(HangulGOColor.paper100)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                    }
                    .buttonStyle(NeoPressButtonStyle())

                    Button {
                        tts.speak(assembled, rate: 0.95, pitch: 1.0)
                    } label: {
                        HStack(spacing: 6) {
                            if tts.isSpeaking {
                                AnimatedWaveformIcon(isAnimating: true, size: 14, color: HangulGOColor.onyx800)
                            } else {
                                HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.onyx800)
                            }
                            Text("Bunyikan")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(HangulGOColor.onyx800)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(HangulGOColor.volt500)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }

            // Dark preview + geometric blueprint
            HStack(spacing: 12) {
                Text(assembled)
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .frame(width: 64, height: 64)
                    .background(HangulGOColor.volt500)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                blueprintDiagram

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("\(selInitial)+\(selVowel)\(selBatchim.isEmpty ? "" : "+\(selBatchim)")")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(HangulGOColor.volt400)

                        PeekableRomanizationText(
                            text: "[\(assembledRom)]",
                            noRomanizationActive: noRomanizationActive,
                            font: .system(size: 12, weight: .semibold, design: .monospaced),
                            color: HangulGOColor.slate300
                        )
                    }

                    Text(activeVowel.orient)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate300)

                    Text(activeBatchim.sound)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HangulGOColor.volt400)
                }

                Spacer(minLength: 0)
            }
            .padding(14)
            .background(HangulGOColor.onyx800)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            // 1. Consonants
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Konsonan Awal (초성)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HangulGOColor.slate500)
                    Spacer()
                    HStack(spacing: 4) {
                        miniCatPill("Dasar (14)", active: consonantTab == .basic) { consonantTab = .basic }
                        miniCatPill("Ganda (5)", active: consonantTab == .double) { consonantTab = .double }
                    }
                }

                let cols = consonantTab == .double ? 5 : 7
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: cols), spacing: 5) {
                    ForEach(visibleConsonants) { item in
                        let active = selInitial == item.glyph
                        Button { selInitial = item.glyph } label: {
                            VStack(spacing: 2) {
                                Text(item.glyph)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                                PeekableRomanizationText(
                                    text: item.hint,
                                    noRomanizationActive: noRomanizationActive,
                                    font: .system(size: 8, weight: .medium, design: .monospaced),
                                    color: active ? HangulGOColor.slate300 : HangulGOColor.slate500,
                                    showUnderlineWhenActive: false
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }

            // 2. Vowels
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Vokal (중성)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HangulGOColor.slate500)
                    Spacer()
                    HStack(spacing: 4) {
                        miniCatPill("Dasar (10)", active: vowelTab == .basic) { vowelTab = .basic }
                        miniCatPill("Gabungan (11)", active: vowelTab == .compound) { vowelTab = .compound }
                    }
                }

                let cols = vowelTab == .basic ? 5 : 6
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: cols), spacing: 5) {
                    ForEach(visibleVowels) { item in
                        let active = selVowel == item.glyph
                        Button { selVowel = item.glyph } label: {
                            VStack(spacing: 2) {
                                Text(item.glyph)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(active ? HangulGOColor.volt400 : HangulGOColor.onyx800)
                                PeekableRomanizationText(
                                    text: item.rom,
                                    noRomanizationActive: noRomanizationActive,
                                    font: .system(size: 8, weight: .medium, design: .monospaced),
                                    color: active ? HangulGOColor.slate300 : HangulGOColor.slate500,
                                    showUnderlineWhenActive: false
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }

            // 3. Batchims
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Batchim (받침)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HangulGOColor.slate500)
                    Spacer()
                    HStack(spacing: 4) {
                        miniCatPill("Umum", active: batchimTab == .common) { batchimTab = .common }
                        miniCatPill("Lainnya", active: batchimTab == .otherSingle) { batchimTab = .otherSingle }
                        miniCatPill("Rangkap", active: batchimTab == .double) { batchimTab = .double }
                    }
                }

                let cols = batchimTab == .common ? 4 : 6
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: cols), spacing: 5) {
                    ForEach(visibleBatchims) { item in
                        let active = selBatchim == item.glyph
                        Button { selBatchim = item.glyph } label: {
                            VStack(spacing: 2) {
                                Text(item.label)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                                PeekableRomanizationText(
                                    text: item.rom.isEmpty ? "tanpa" : "-\(item.rom)",
                                    noRomanizationActive: noRomanizationActive,
                                    font: .system(size: 8, weight: .medium, design: .monospaced),
                                    color: active ? HangulGOColor.slate300 : HangulGOColor.slate500,
                                    showUnderlineWhenActive: false
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 22, shadow: .small)
    }

    private func miniCatPill(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.slate500)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
        }
        .buttonStyle(NeoPressButtonStyle())
    }

    private var blueprintDiagram: some View {
        let hasBatchim = !selBatchim.isEmpty

        return VStack(spacing: 3) {
            switch activeVowel.layoutType {
            case .right:
                HStack(spacing: 3) {
                    blueprintCell("C", fill: HangulGOColor.volt500.opacity(0.2), border: HangulGOColor.volt400, text: HangulGOColor.volt400)
                    blueprintCell("V", fill: HangulGOColor.popViolet.opacity(0.25), border: HangulGOColor.popViolet, text: HangulGOColor.paper50)
                }
            case .bottom:
                VStack(spacing: 3) {
                    blueprintCell("C", fill: HangulGOColor.volt500.opacity(0.2), border: HangulGOColor.volt400, text: HangulGOColor.volt400)
                    blueprintCell("V", fill: HangulGOColor.popViolet.opacity(0.25), border: HangulGOColor.popViolet, text: HangulGOColor.paper50)
                }
            case .compound:
                HStack(spacing: 3) {
                    VStack(spacing: 2) {
                        blueprintCell("C", fill: HangulGOColor.volt500.opacity(0.2), border: HangulGOColor.volt400, text: HangulGOColor.volt400)
                        blueprintCell("V1", fill: HangulGOColor.popViolet.opacity(0.25), border: HangulGOColor.popViolet, text: HangulGOColor.paper50)
                    }
                    blueprintCell("V2", fill: HangulGOColor.popViolet.opacity(0.25), border: HangulGOColor.popViolet, text: HangulGOColor.paper50)
                }
            }

            Text(hasBatchim ? "받침 \(selBatchim)" : "tanpa 받침")
                .font(.system(size: 7, weight: .bold, design: .monospaced))
                .foregroundStyle(hasBatchim ? HangulGOColor.paper50 : HangulGOColor.slate400)
                .frame(maxWidth: .infinity)
                .frame(height: 16)
                .background(hasBatchim ? HangulGOColor.popCoral.opacity(0.85) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(
                            hasBatchim ? HangulGOColor.popCoral : HangulGOColor.slate500,
                            style: hasBatchim ? StrokeStyle(lineWidth: 1) : StrokeStyle(lineWidth: 1, dash: [3, 2])
                        )
                )
        }
        .padding(5)
        .frame(width: 68, height: 68)
        .background(HangulGOColor.onyx900)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.slate500.opacity(0.4), lineWidth: 1))
    }

    private func blueprintCell(_ label: String, fill: Color, border: Color, text: Color) -> some View {
        Text(label)
            .font(.system(size: 8, weight: .bold, design: .monospaced))
            .foregroundStyle(text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(border, lineWidth: 1))
    }

    // MARK: - Sub-Tab 3: Geser Bunyi

    private func soundShiftCard(_ shift: SoundShiftCardSeed) -> some View {
        let isNasal = shift.ruleType == "nasalization"

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Geser Bunyi")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(HangulGOColor.onyx800)
                Spacer()
                Text(shift.rule)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(isNasal ? HangulGOColor.onyx800 : HangulGOColor.popViolet)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(isNasal ? HangulGOColor.popSky.opacity(0.16) : HangulGOColor.popViolet.opacity(0.12))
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
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.slate500)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    VStack(spacing: 2) {
                        Text("TERTULIS")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundStyle(HangulGOColor.slate400)
                        Text(shift.written)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(HangulGOColor.paper50)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.slate200, lineWidth: 1))

                    HangulGOIcon(kind: .arrowRight, size: 14, color: HangulGOColor.onyx800)
                        .frame(width: 30, height: 30)
                        .background(HangulGOColor.paper50)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(HangulGOColor.slate200, lineWidth: 1))
                        .offset(x: arrowPulse ? 2.5 : -1.5)

                    VStack(spacing: 2) {
                        Text("TERUCAP")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundStyle(HangulGOColor.volt400)
                        Text(shift.spoken)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(HangulGOColor.volt400)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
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
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(HangulGOColor.onyx800)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(HangulGOColor.paper50)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                    }
                    .buttonStyle(NeoPressButtonStyle())

                    Button {
                        tts.speak(shift.written, rate: 0.65, pitch: 1.0)
                    } label: {
                        HStack(spacing: 5) {
                            HangulGOIcon(kind: .turtle, size: 12, color: HangulGOColor.slate500)
                            Text("0.65x")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(HangulGOColor.slate500)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(HangulGOColor.paper50)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                    }
                    .buttonStyle(NeoPressButtonStyle())

                    Spacer()
                }

                Text(shift.arrowDesc)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(HangulGOColor.slate500)
                    .fixedSize(horizontal: false, vertical: true)

                Divider().overlay(HangulGOColor.paper200)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Pelafalan alami \"\(shift.written)\" adalah:")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HangulGOColor.onyx800)

                    HStack(spacing: 8) {
                        ForEach(shift.quizChoices, id: \.self) { choice in
                            let isPicked = pickedShiftChoice == choice
                            let isRight = choice == shift.spoken
                            let fillColor: Color = {
                                guard pickedShiftChoice != nil else { return HangulGOColor.paper50 }
                                if isRight { return HangulGOColor.volt500 }
                                if isPicked { return HangulGOColor.popCoral.opacity(0.16) }
                                return HangulGOColor.paper50
                            }()
                            let borderColor: Color = {
                                guard pickedShiftChoice != nil else { return HangulGOColor.slate200 }
                                if isRight { return HangulGOColor.volt500 }
                                if isPicked { return HangulGOColor.popCoral }
                                return HangulGOColor.slate200
                            }()
                            let textColor: Color = (pickedShiftChoice != nil && isPicked && !isRight) ? HangulGOColor.popCoral : HangulGOColor.onyx800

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
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(textColor)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(fillColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(borderColor, lineWidth: 1))
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }
                }
            }
            .padding(14)
            .background(HangulGOColor.paper100)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(HangulGOColor.slate200, lineWidth: 1))
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 22, shadow: .small)
    }
}
