import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    @Published var mistralAPIKey: String?
    @Published var selectedTab: AppTab = .ritual

    init() {
        let stored = KeychainStore.shared.read(.mistralAPIKey)
        self.mistralAPIKey = stored
        self.hasCompletedOnboarding = stored != nil
    }

    func setMistralKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        KeychainStore.shared.write(.mistralAPIKey, value: trimmed)
        mistralAPIKey = trimmed
        hasCompletedOnboarding = true
    }

    func skipOnboarding() {
        hasCompletedOnboarding = true
    }

    func clearMistralKey() {
        KeychainStore.shared.delete(.mistralAPIKey)
        mistralAPIKey = nil
        hasCompletedOnboarding = false
    }
}

enum AppTab: Hashable {
    case ritual
    case oracle
    case field
    case journal
    case sphere
}
