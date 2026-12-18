import Foundation
import AVFoundation

/// Offline voice reader (AVSpeechSynthesizer) for language picker and Labour Rights voice cards.
final class Speaker: NSObject, ObservableObject {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()
    @Published var isSpeaking = false

    func speak(_ text: String, langCode: String) {
        stop()
        let info = Langs.of(langCode)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: info.voice)
            ?? AVSpeechSynthesisVoice(language: langCode)
            ?? AVSpeechSynthesisVoice(language: "en-GB")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        isSpeaking = true
        synth.speak(utterance)
    }

    func stop() {
        if synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
}
