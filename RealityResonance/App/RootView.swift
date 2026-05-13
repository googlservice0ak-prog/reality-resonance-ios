import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            AmbientBackground()
                .ignoresSafeArea()

            if appState.hasCompletedOnboarding {
                MainTabs()
                    .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: appState.hasCompletedOnboarding)
    }
}

private struct MainTabs: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            RitualView()
                .tabItem {
                    Label("Rituel", systemImage: "sparkles")
                }
                .tag(AppTab.ritual)

            OracleView()
                .tabItem {
                    Label("Oracle", systemImage: "die.face.5")
                }
                .tag(AppTab.oracle)

            FieldView()
                .tabItem {
                    Label("Champ", systemImage: "waveform.path.ecg")
                }
                .tag(AppTab.field)

            JournalView()
                .tabItem {
                    Label("Journal", systemImage: "book.closed")
                }
                .tag(AppTab.journal)

            SphereView()
                .tabItem {
                    Label("Sphère", systemImage: "circle.dotted")
                }
                .tag(AppTab.sphere)
        }
        .tint(Theme.gold)
    }
}

struct AmbientBackground: View {
    @State private var animate = false

    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.02, green: 0.02, blue: 0.06),
                Color(red: 0.06, green: 0.06, blue: 0.14),
                Color(red: 0.03, green: 0.04, blue: 0.10)
            ],
            startPoint: animate ? .topLeading : .bottomTrailing,
            endPoint: animate ? .bottomTrailing : .topLeading
        )
        .overlay(
            RadialGradient(
                colors: [
                    Color(red: 0.55, green: 0.45, blue: 0.85).opacity(0.18),
                    .clear
                ],
                center: animate ? .topLeading : .bottomTrailing,
                startRadius: 50,
                endRadius: 600
            )
            .blendMode(.screen)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 24).repeatForever(autoreverses: true)) {
                animate.toggle()
            }
        }
    }
}
