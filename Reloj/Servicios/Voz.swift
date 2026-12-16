import AVFoundation

/// Canta el marcador en español por el altavoz o los auriculares.
final class Voz: NSObject, AVSpeechSynthesizerDelegate {
    private let sintetizador = AVSpeechSynthesizer()

    /// La mejor voz de España que tenga el reloj. Si no hay ninguna mejorada,
    /// la de serie. Las más naturales, las de Siri, Apple no las presta a otras apps.
    private lazy var voz: AVSpeechSynthesisVoice? = AVSpeechSynthesisVoice.speechVoices()
        .filter { $0.language == "es-ES" && $0.quality != .default && $0.voiceTraits.isEmpty }
        .max { $0.quality.rawValue < $1.quality.rawValue }
        ?? AVSpeechSynthesisVoice(language: "es-ES")

    override init() {
        super.init()
        sintetizador.delegate = self
    }

    func decir(_ texto: String) {
        callar()
        do {
            let sesion = AVAudioSession.sharedInstance()
            // Baja la música mientras habla, sin pararla.
            try sesion.setCategory(.playback, mode: .default, options: [.duckOthers])
            try sesion.setActive(true)
        } catch {
            print("No se pudo preparar el audio: \(error)")
        }
        let frase = AVSpeechUtterance(string: texto)
        frase.voice = voz
        sintetizador.speak(frase)
    }

    func callar() {
        guard sintetizador.isSpeaking else { return }
        sintetizador.stopSpeaking(at: .immediate)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        devolverAudio()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        // Si ya ha empezado otra frase, el audio sigue siendo nuestro.
        if !synthesizer.isSpeaking { devolverAudio() }
    }

    private func devolverAudio() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
