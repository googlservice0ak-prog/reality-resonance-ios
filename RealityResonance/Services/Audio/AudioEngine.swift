import Foundation
import AVFoundation
import Combine

@MainActor
final class AudioEngine: ObservableObject {
    static let shared = AudioEngine()

    @Published private(set) var isPlaying: Bool = false
    @Published var currentPreset: FrequencyPreset = .schumann

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var sampleRate: Double = 44100
    private var attached: Bool = false

    private init() {}

    func configureSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true, options: [])
        } catch {
            // Best-effort
        }
    }

    func play(_ preset: FrequencyPreset, durationSeconds: Double = 60) {
        configureSession()
        currentPreset = preset
        if !attached {
            engine.attach(player)
            attached = true
        }
        let outputFormat = engine.outputNode.inputFormat(forBus: 0)
        sampleRate = outputFormat.sampleRate
        engine.connect(player, to: engine.mainMixerNode, format: outputFormat)

        let buffer = makeBuffer(preset: preset, durationSeconds: durationSeconds, format: outputFormat)
        do {
            try engine.start()
            player.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
            player.play()
            isPlaying = true
        } catch {
            isPlaying = false
        }
    }

    func stop() {
        player.stop()
        engine.stop()
        isPlaying = false
    }

    private func makeBuffer(preset: FrequencyPreset, durationSeconds: Double, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(min(durationSeconds, 5) * format.sampleRate) // 5s loop max
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let channels = Int(format.channelCount)
        let sr = format.sampleRate
        let twoPi = 2.0 * Double.pi
        let amplitude: Float = 0.18

        switch preset.kind {
        case .single(let freq):
            for ch in 0..<channels {
                guard let channelData = buffer.floatChannelData?[ch] else { continue }
                for f in 0..<Int(frames) {
                    let t = Double(f) / sr
                    channelData[f] = Float(sin(twoPi * freq * t)) * amplitude
                }
            }
        case .binaural(let left, let right):
            // Requires headphones to perceive the beat
            for ch in 0..<channels {
                guard let channelData = buffer.floatChannelData?[ch] else { continue }
                let freq = ch == 0 ? left : right
                for f in 0..<Int(frames) {
                    let t = Double(f) / sr
                    channelData[f] = Float(sin(twoPi * freq * t)) * amplitude
                }
            }
        case .isochronic(let carrier, let pulse):
            for ch in 0..<channels {
                guard let channelData = buffer.floatChannelData?[ch] else { continue }
                for f in 0..<Int(frames) {
                    let t = Double(f) / sr
                    let envelope = 0.5 + 0.5 * sin(twoPi * pulse * t)
                    let carrierWave = sin(twoPi * carrier * t)
                    channelData[f] = Float(carrierWave * envelope) * amplitude
                }
            }
        case .schumann:
            // 7.83 Hz is below audible. We use it as binaural offset on a 200 Hz carrier.
            for ch in 0..<channels {
                guard let channelData = buffer.floatChannelData?[ch] else { continue }
                let freq = ch == 0 ? 200.0 : 207.83
                for f in 0..<Int(frames) {
                    let t = Double(f) / sr
                    channelData[f] = Float(sin(twoPi * freq * t)) * amplitude
                }
            }
        }
        return buffer
    }
}

struct FrequencyPreset: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let kind: Kind

    enum Kind: Hashable {
        case single(Double)
        case binaural(left: Double, right: Double)
        case isochronic(carrier: Double, pulse: Double)
        case schumann
    }

    static let schumann = FrequencyPreset(
        id: "schumann",
        name: "Schumann 7.83 Hz",
        description: "Battement binaural 200 / 207.83 Hz — ancrage planétaire",
        kind: .schumann
    )

    static let solfeggio528 = FrequencyPreset(
        id: "solfeggio_528",
        name: "528 Hz",
        description: "Fréquence solfeggio dite de transformation",
        kind: .single(528)
    )

    static let solfeggio432 = FrequencyPreset(
        id: "solfeggio_432",
        name: "432 Hz",
        description: "Accord alternatif souvent associé au calme",
        kind: .single(432)
    )

    static let alphaBinaural = FrequencyPreset(
        id: "alpha_10",
        name: "Alpha 10 Hz",
        description: "Battement binaural 200 / 210 Hz — relaxation éveillée",
        kind: .binaural(left: 200, right: 210)
    )

    static let thetaBinaural = FrequencyPreset(
        id: "theta_6",
        name: "Theta 6 Hz",
        description: "Battement binaural 200 / 206 Hz — méditation profonde",
        kind: .binaural(left: 200, right: 206)
    )

    static let gammaIsochronic = FrequencyPreset(
        id: "gamma_40",
        name: "Gamma 40 Hz",
        description: "Pulsation isochronique sur porteuse 220 Hz — insight",
        kind: .isochronic(carrier: 220, pulse: 40)
    )

    static let all: [FrequencyPreset] = [
        .schumann, .solfeggio432, .solfeggio528, .alphaBinaural, .thetaBinaural, .gammaIsochronic
    ]
}
