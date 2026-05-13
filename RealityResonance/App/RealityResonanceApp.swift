import SwiftUI
import SwiftData

@main
struct RealityResonanceApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(.dark)
                .modelContainer(for: [JournalEntry.self, RitualSession.self, OracleAttempt.self])
        }
    }
}
