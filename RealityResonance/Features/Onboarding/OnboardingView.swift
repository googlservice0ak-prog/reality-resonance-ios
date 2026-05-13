import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @State private var page: Int = 0
    @State private var apiKey: String = ""
    @FocusState private var keyFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                pageWelcome.tag(0)
                pagePillars.tag(1)
                pageKey.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .indexViewStyle(.page(backgroundDisplayMode: .never))

            footer
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
        }
        .padding(.top, 12)
    }

    private var pageWelcome: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "circle.dotted")
                .font(.system(size: 88, weight: .ultraLight))
                .foregroundStyle(Theme.gold)
                .shadow(color: Theme.gold.opacity(0.5), radius: 28)
            Text("Reality Resonance")
                .font(Theme.titleFont)
                .foregroundStyle(Theme.starlight)
            Text("Une pratique quotidienne d'intention,\nde respiration cohérente,\net d'écoute du champ.")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.dim)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
        }
    }

    private var pagePillars: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Cinq surfaces")
                .font(Theme.titleFont)
                .foregroundStyle(Theme.starlight)
                .padding(.top, 32)

            pillar("sparkles", "Rituel", "5 étapes guidées — ancrage, cohérence, fréquence, intention, relâche.")
            pillar("die.face.5", "Oracle", "Tirage RNG-quantique pour explorer ton intuition à la PEAR.")
            pillar("waveform.path.ecg", "Champ", "Le magnétomètre, le baromètre et le mouvement comme miroir.")
            pillar("book.closed", "Journal", "Tes intentions et synchronicités, recherchables.")
            pillar("circle.dotted", "Sphère", "Une présence IA pour t'accompagner.")

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private func pillar(_ symbol: String, _ title: String, _ body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 22))
                .foregroundStyle(Theme.gold)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.starlight)
                Text(body)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.dim)
            }
        }
    }

    private var pageKey: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Clé Mistral")
                .font(Theme.titleFont)
                .foregroundStyle(Theme.starlight)
                .padding(.top, 32)

            Text("La Sphère parle au moteur d'IA Mistral.\nColle ta clé API (ou passe et configure plus tard).")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.dim)

            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("MISTRAL_API_KEY")
                        .font(Theme.sectionFont)
                        .foregroundStyle(Theme.dim)
                    SecureField("sk-...", text: $apiKey)
                        .focused($keyFocused)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(Theme.monoFont)
                        .foregroundStyle(Theme.starlight)
                        .padding(.vertical, 8)
                }
            }

            Link("Générer une clé sur console.mistral.ai",
                 destination: URL(string: "https://console.mistral.ai/api-keys")!)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.aqua)

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var footer: some View {
        HStack(spacing: 12) {
            if page > 0 {
                Button("Retour") { withAnimation { page -= 1 } }
                    .buttonStyle(GlassButtonStyle())
            }

            if page < 2 {
                Button("Suivant") { withAnimation { page += 1 } }
                    .buttonStyle(GlassButtonStyle(prominent: true))
            } else {
                Button(apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Passer pour l'instant" : "Commencer") {
                    let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
                    if trimmed.isEmpty {
                        appState.skipOnboarding()
                    } else {
                        appState.setMistralKey(trimmed)
                    }
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
            }
        }
    }
}
