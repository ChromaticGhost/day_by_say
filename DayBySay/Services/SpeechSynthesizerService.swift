import Foundation
import AVFoundation

/// Provides zero-latency, offline native speech synthesis for vocabulary terms and sentences in any supported language.
@MainActor
public final class SpeechSynthesizerService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published public var isSpeaking: Bool = false
    @Published public var currentlySpeakingText: String? = nil

    private let synthesizer = AVSpeechSynthesizer()

    public override init() {
        super.init()
        synthesizer.delegate = self
    }

    /// Speaks text in the specified language at a clear, learner-friendly pace.
    public func speak(_ text: String, in language: AppLanguage, rate: Float = 0.44) {
        speak(text: text, languageCode: language.ttsLocale, rate: rate)
    }

    /// Speaks text at an ultra-slow pace for learners analyzing syllables and tones.
    public func speakSlowly(_ text: String, in language: AppLanguage = .english) {
        speak(text: text, languageCode: language.ttsLocale, rate: 0.28)
    }

    /// Speaks text in the specified BCP-47 locale.
    public func speak(text: String, languageCode: String, rate: Float = 0.44) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        // Stop any current utterance
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            print("Failed to activate audio session for TTS: \(error)")
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        utterance.pitchMultiplier = 1.0
        utterance.voice = resolveVoice(for: languageCode)

        currentlySpeakingText = text
        isSpeaking = true

        synthesizer.speak(utterance)
    }

    private func resolveVoice(for languageCode: String) -> AVSpeechSynthesisVoice? {
        if let exact = AVSpeechSynthesisVoice(language: languageCode) {
            return exact
        }
        let basePrefix = languageCode.split(separator: "-").first.map(String.init) ?? languageCode
        if let match = AVSpeechSynthesisVoice.speechVoices().first(where: {
            $0.language.lowercased().hasPrefix(basePrefix.lowercased())
        }) {
            return match
        }
        return AVSpeechSynthesisVoice(language: "en-US")
    }

    public func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
        currentlySpeakingText = nil
    }

    // MARK: - AVSpeechSynthesizerDelegate

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.currentlySpeakingText = nil
        }
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.currentlySpeakingText = nil
        }
    }
}
