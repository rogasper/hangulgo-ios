import AVFoundation
import Foundation
import Observation

@MainActor
@Observable
final class KoreanTTSService: NSObject, AVSpeechSynthesizerDelegate {
    private(set) var isSpeaking: Bool = false
    var lastBannerText: String? = nil

    private let synthesizer = AVSpeechSynthesizer()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, rate: Float = 0.95, pitch: Float = 1.0, voiceIndex: Int = 0) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        configureAudioSessionIfNeeded()

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: trimmed)
        let koVoices = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.lowercased().hasPrefix("ko") }
            .sorted { $0.identifier < $1.identifier }

        if !koVoices.isEmpty {
            let safeIndex = abs(voiceIndex) % koVoices.count
            utterance.voice = koVoices[safeIndex]
        } else {
            utterance.voice = AVSpeechSynthesisVoice(language: "ko-KR")
        }

        let scaledRate = AVSpeechUtteranceDefaultSpeechRate * rate
        utterance.rate = min(
            max(scaledRate, AVSpeechUtteranceMinimumSpeechRate),
            AVSpeechUtteranceMaximumSpeechRate
        )
        utterance.pitchMultiplier = min(max(pitch, 0.5), 2.0)

        isSpeaking = true
        lastBannerText = String(
            format: "Audio ko-KR: \"%@\" (%.2fx · Pitch %.2f)",
            trimmed,
            rate,
            pitch
        )
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    func dismissBanner() {
        lastBannerText = nil
    }

    private func configureAudioSessionIfNeeded() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }

    // MARK: - AVSpeechSynthesizerDelegate

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = false
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = false
        }
    }
}
