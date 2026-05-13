import SwiftUI
import SwiftData

enum RitualStage: Int, CaseIterable {
    case intro = 0
    case anchor
    case coherence
    case frequency
    case intention
    case release
    case complete

    var title: String {
        switch self {
        case .intro:     return "Rituel"
        case .anchor:    return "Ancrage"
        case .coherence: return "Cohérence"
        case .frequency: return "Fréquence"
        case .intention: return "Intention"
        case .release:   return "Relâche"
        case .complete:  return "Merci"
        }
    }
}

@MainActor
final class RitualViewModel: ObservableObject {
    @Published var stage: RitualStage = .intro
    @Published var sessionStartedAt: Date?
    @Published var avgCoherence: Double = 0
    @Published var avgHRV: Double = 0
    @Published var selectedPreset: FrequencyPreset = .schumann
    @Published var intentionText: String = ""

    func start() {
        sessionStartedAt = .now
        stage = .anchor
    }

    func advance() {
        if let next = RitualStage(rawValue: stage.rawValue + 1) {
            stage = next
        }
    }

    func reset() {
        stage = .intro
        sessionStartedAt = nil
        avgCoherence = 0
        avgHRV = 0
        intentionText = ""
    }
}

struct RitualView: View {
    @StateObject private var vm = RitualViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            ZStack {
                switch vm.stage {
                case .intro:     IntroStage(vm: vm)
                case .anchor:    AnchorStage(vm: vm)
                case .coherence: CoherenceStage(vm: vm)
                case .frequency: FrequencyStage(vm: vm)
                case .intention: IntentionStage(vm: vm)
                case .release:   ReleaseStage(vm: vm)
                case .complete:  CompleteStage(vm: vm, save: saveSession)
                }
            }
            .animation(.easeInOut(duration: 0.45), value: vm.stage)
            .navigationTitle(vm.stage.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if vm.stage != .intro && vm.stage != .complete {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(role: .destructive) { vm.reset() } label: {
                            Image(systemName: "xmark")
                        }
                        .tint(Theme.dim)
                    }
                }
            }
        }
    }

    private func saveSession() {
        let session = RitualSession(
            startedAt: vm.sessionStartedAt ?? .now,
            endedAt: .now,
            coherenceScore: vm.avgCoherence,
            avgHRV: vm.avgHRV,
            frequencyHz: nil,
            releaseCompleted: true
        )
        modelContext.insert(session)
        if !vm.intentionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let entry = JournalEntry(
                date: .now,
                kind: .intention,
                bodyText: vm.intentionText
            )
            modelContext.insert(entry)
        }
        try? modelContext.save()
    }
}

private struct IntroStage: View {
    @ObservedObject var vm: RitualViewModel

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            BreathingOrb()
                .frame(width: 220, height: 220)
            Text("Cinq étapes\npour s'asseoir dans soi")
                .multilineTextAlignment(.center)
                .font(.system(size: 22, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
            Spacer()
            Button("Commencer") { vm.start() }
                .buttonStyle(GlassButtonStyle(prominent: true))
                .padding(.horizontal, 32)
                .padding(.bottom, 24)
        }
    }
}

private struct AnchorStage: View {
    @ObservedObject var vm: RitualViewModel
    @StateObject private var motion = MotionService.shared
    @State private var heldFor: Double = 0
    private let target: Double = 5.0
    @State private var lastTick: Date = .now

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Pose tes pieds.\nDépose le téléphone\nou tiens-le immobile.")
                .multilineTextAlignment(.center)
                .font(.system(size: 22, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
                .padding(.horizontal, 24)

            Spacer()

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Stabilité")
                            .font(Theme.sectionFont)
                            .foregroundStyle(Theme.dim)
                        Spacer()
                        Text(String(format: "%.0f%%", motion.stability * 100))
                            .font(Theme.monoFont)
                            .foregroundStyle(Theme.gold)
                    }
                    ProgressView(value: heldFor, total: target)
                        .tint(Theme.gold)
                    Text(String(format: "Maintenu %.1fs / %.0fs", heldFor, target))
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.dim)
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .onAppear {
            motion.start()
            lastTick = .now
        }
        .task { await heldLoop() }
    }

    private func heldLoop() async {
        while vm.stage == .anchor {
            try? await Task.sleep(nanoseconds: 100_000_000)
            let now = Date()
            let dt = now.timeIntervalSince(lastTick)
            lastTick = now
            if motion.stability > 0.7 {
                heldFor = min(target, heldFor + dt)
            } else {
                heldFor = max(0, heldFor - dt * 0.5)
            }
            if heldFor >= target {
                HapticService.shared.anchor()
                vm.advance()
                return
            }
        }
    }
}

private struct CoherenceStage: View {
    @ObservedObject var vm: RitualViewModel
    @StateObject private var hrv = HRVAnalyzer.shared
    @State private var elapsed: TimeInterval = 0
    @State private var coherenceSamples: [Double] = []
    @State private var hrvSamples: [Double] = []
    private let totalSeconds: TimeInterval = 90

    var body: some View {
        VStack(spacing: 20) {
            Text("Pose la pulpe d'un doigt\nsur la caméra arrière.\nRespire 6 secondes en, 6 secondes out.")
                .multilineTextAlignment(.center)
                .font(.system(size: 18, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
                .padding(.horizontal, 24)
                .padding(.top, 20)

            BreathingOrb(breathPeriod: 12)
                .frame(width: 240, height: 240)

            GlassCard {
                HStack(alignment: .firstTextBaseline, spacing: 16) {
                    metric("Pouls", value: hrv.instantaneousBPM, suffix: " bpm")
                    Divider().frame(height: 30)
                    metric("HRV", value: hrv.rmssd, suffix: " ms")
                    Divider().frame(height: 30)
                    metric("Cohérence", value: hrv.coherenceScore * 100, suffix: " %")
                }
            }
            .padding(.horizontal, 24)

            if hrv.signalStrength < 0.45 {
                Label("Pose ton doigt sur la caméra arrière", systemImage: "hand.point.up.left.fill")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.gold)
                    .padding(8)
                    .background(.ultraThinMaterial, in: Capsule())
            }

            ProgressView(value: elapsed, total: totalSeconds)
                .tint(Theme.aqua)
                .padding(.horizontal, 32)
                .padding(.top, 4)

            Spacer()

            Button("Continuer") {
                finish()
            }
            .buttonStyle(GlassButtonStyle(prominent: elapsed >= totalSeconds))
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
            .disabled(elapsed < 5)
        }
        .onAppear {
            hrv.start()
        }
        .onDisappear {
            hrv.stop()
        }
        .task { await tick() }
    }

    private func metric(_ label: String, value: Double, suffix: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.dim)
            Text(String(format: "%.0f", value) + suffix)
                .font(Theme.monoFont)
                .foregroundStyle(Theme.starlight)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tick() async {
        let started = Date()
        while vm.stage == .coherence {
            try? await Task.sleep(nanoseconds: 250_000_000)
            elapsed = Date().timeIntervalSince(started)
            if hrv.coherenceScore > 0 {
                coherenceSamples.append(hrv.coherenceScore)
                hrvSamples.append(hrv.rmssd)
            }
            if elapsed >= totalSeconds {
                finish()
                return
            }
        }
    }

    private func finish() {
        if !coherenceSamples.isEmpty {
            vm.avgCoherence = coherenceSamples.reduce(0, +) / Double(coherenceSamples.count)
        }
        if !hrvSamples.isEmpty {
            vm.avgHRV = hrvSamples.reduce(0, +) / Double(hrvSamples.count)
        }
        hrv.stop()
        vm.advance()
    }
}

private struct FrequencyStage: View {
    @ObservedObject var vm: RitualViewModel
    @StateObject private var audio = AudioEngine.shared

    var body: some View {
        VStack(spacing: 18) {
            Text("Choisis une fréquence.\nUtilise des écouteurs pour les battements binauraux.")
                .multilineTextAlignment(.center)
                .font(.system(size: 16, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
                .padding(.horizontal, 24)
                .padding(.top, 16)

            CymaticView(preset: vm.selectedPreset)
                .frame(height: 220)
                .padding(.horizontal, 24)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(FrequencyPreset.all) { preset in
                        Button {
                            vm.selectedPreset = preset
                            audio.play(preset)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.name)
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundStyle(Theme.starlight)
                                    Text(preset.description)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.dim)
                                }
                                Spacer()
                                if vm.selectedPreset == preset && audio.isPlaying {
                                    Image(systemName: "waveform")
                                        .foregroundStyle(Theme.gold)
                                }
                            }
                            .padding(14)
                            .liquidGlass(cornerRadius: 16)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }

            Button(audio.isPlaying ? "Continuer" : "Passer cette étape") {
                audio.stop()
                vm.advance()
            }
            .buttonStyle(GlassButtonStyle(prominent: audio.isPlaying))
            .padding(.horizontal, 32)
            .padding(.bottom, 16)
        }
        .onDisappear { audio.stop() }
    }
}

private struct IntentionStage: View {
    @ObservedObject var vm: RitualViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 18) {
            Text("Formule au présent,\nà la première personne,\nconcrète.")
                .multilineTextAlignment(.center)
                .font(.system(size: 18, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
                .padding(.horizontal, 24)
                .padding(.top, 16)

            GlassCard {
                TextField("Je…", text: $vm.intentionText, axis: .vertical)
                    .lineLimit(4...8)
                    .focused($focused)
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.starlight)
            }
            .padding(.horizontal, 24)

            Spacer()

            Button("Sceller") {
                vm.advance()
            }
            .buttonStyle(GlassButtonStyle(prominent: !vm.intentionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
            .disabled(vm.intentionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .onAppear { focused = true }
    }
}

private struct ReleaseStage: View {
    @ObservedObject var vm: RitualViewModel
    @State private var fadeOut: Bool = false

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            BreathingOrb(breathPeriod: 8)
                .frame(width: 260, height: 260)
                .opacity(fadeOut ? 0 : 1)

            Text(fadeOut ? "Lâche." : "Et maintenant, lâche.")
                .font(.system(size: 22, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
                .opacity(fadeOut ? 0.3 : 1)
            Spacer()
        }
        .onAppear {
            HapticService.shared.release(duration: 5)
            withAnimation(.easeInOut(duration: 5)) {
                fadeOut = true
            }
            Task {
                try? await Task.sleep(nanoseconds: 5_500_000_000)
                vm.advance()
            }
        }
    }
}

private struct CompleteStage: View {
    @ObservedObject var vm: RitualViewModel
    let save: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 80, weight: .ultraLight))
                .foregroundStyle(Theme.gold)
            Text("Session enregistrée.")
                .font(.system(size: 22, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
            if vm.avgCoherence > 0 {
                Text(String(format: "Cohérence moyenne : %.0f%%", vm.avgCoherence * 100))
                    .font(Theme.monoFont)
                    .foregroundStyle(Theme.dim)
            }
            Spacer()
            Button("Terminer") {
                save()
                vm.reset()
            }
            .buttonStyle(GlassButtonStyle(prominent: true))
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
    }
}
