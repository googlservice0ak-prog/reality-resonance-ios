import SwiftUI
import SwiftData

@MainActor
final class SphereViewModel: ObservableObject {
    @Published var messages: [MistralChatMessage] = []
    @Published var pending: String = ""
    @Published var isThinking: Bool = false
    @Published var lastError: String?

    func send() async {
        let prompt = pending.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }
        pending = ""
        let userMsg = MistralChatMessage.user(prompt)
        messages.append(userMsg)
        isThinking = true
        defer { isThinking = false }
        do {
            let reply = try await AgentRouter.ask(.confidant, prompt: prompt, history: Array(messages.dropLast()))
            messages.append(.assistant(reply))
            lastError = nil
        } catch {
            lastError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}

struct SphereView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var vm = SphereViewModel()
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if appState.mistralAPIKey == nil {
                    missingKeyBanner
                }
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(vm.messages.enumerated()), id: \.offset) { idx, msg in
                                Bubble(message: msg)
                                    .id(idx)
                            }
                            if vm.isThinking {
                                ThinkingBubble()
                            }
                            if let err = vm.lastError {
                                Text(err)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.red.opacity(0.85))
                                    .padding(.horizontal, 16)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: vm.messages.count) { _, _ in
                        if let last = vm.messages.indices.last {
                            withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                        }
                    }
                }
                inputBar
            }
            .navigationTitle("Sphère")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var missingKeyBanner: some View {
        VStack(spacing: 6) {
            Text("Ajoute ta clé Mistral pour activer la Sphère")
                .font(.system(size: 14, weight: .medium, design: .rounded))
            Button("Configurer") {
                appState.clearMistralKey()
            }
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundStyle(Theme.gold)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Demande quelque chose…", text: $vm.pending, axis: .vertical)
                .lineLimit(1...4)
                .focused($inputFocused)
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.starlight)
                .padding(12)
                .liquidGlass(cornerRadius: 20)

            Button {
                Task { await vm.send() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Theme.gold)
            }
            .disabled(vm.pending.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || vm.isThinking)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .padding(.top, 8)
    }
}

private struct Bubble: View {
    let message: MistralChatMessage

    var body: some View {
        let isUser = message.role == "user"
        HStack {
            if isUser { Spacer(minLength: 40) }
            Text(message.content)
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundStyle(Theme.starlight)
                .padding(14)
                .background(
                    isUser ? Theme.gold.opacity(0.18) : Color.white.opacity(0.05),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
                )
            if !isUser { Spacer(minLength: 40) }
        }
    }
}

private struct ThinkingBubble: View {
    @State private var on = false
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Circle()
                    .fill(Theme.gold.opacity(on ? 0.9 : 0.3))
                    .frame(width: 6, height: 6)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true).delay(Double(i) * 0.15), value: on)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onAppear { on = true }
    }
}
