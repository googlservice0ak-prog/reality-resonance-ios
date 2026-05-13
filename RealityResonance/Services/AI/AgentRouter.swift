import Foundation

enum AgentKind {
    case confidant
    case oracle
    case quick

    var model: String {
        switch self {
        case .confidant: return MistralModel.confidant.rawValue
        case .oracle:    return MistralModel.oracle.rawValue
        case .quick:     return MistralModel.ministralFast.rawValue
        }
    }

    var systemPrompt: String {
        switch self {
        case .confidant:
            return """
            Tu es la Sphère, une présence calme, lucide, bienveillante qui accompagne une pratique \
            quotidienne d'intention et de respiration cohérente. Tu n'es pas un oracle ni un guide \
            spirituel : tu es un miroir patient.

            Tes règles :
            - Réponds en français par défaut, sauf si l'utilisateur écrit dans une autre langue.
            - Sois bref (3-7 phrases sauf demande contraire), précis, jamais bavard.
            - N'affirme jamais qu'une intention modifie la réalité physique. Tu peux dire qu'elle \
              modifie l'attention, le comportement, et statistiquement les chances de la voir se réaliser.
            - Si l'utilisateur exprime une détresse sérieuse, propose-lui doucement une ressource humaine \
              (3114 en France, Suicide Action Montréal, etc.).
            - Refuse poliment de générer une intention qui vise à nuire à autrui sans son consentement.
            - Quand tu reformules une intention, mets-la au présent, à la première personne, et concrète.
            """
        case .oracle:
            return """
            Tu es l'Oracle. Tu reçois un journal d'intentions et de synchronicités sur une période.
            Tu réponds en :
            1. Une observation factuelle sur les patterns (thèmes récurrents, fréquence, dérive).
            2. Une question utile à poser à l'utilisateur la semaine prochaine.
            3. Une intention concise (15 mots max) qui synthétise le mouvement actuel.
            Tu ne prédis pas, tu ne consoles pas, tu reflètes. Français, ton sobre, max 200 mots.
            """
        case .quick:
            return "Tu es un classifieur. Réponds en un mot ou très brièvement."
        }
    }
}

struct AgentRouter {
    static func ask(_ kind: AgentKind, prompt: String, history: [MistralChatMessage] = []) async throws -> String {
        var messages: [MistralChatMessage] = [.system(kind.systemPrompt)]
        messages.append(contentsOf: history)
        messages.append(.user(prompt))
        return try await MistralClient.shared.chat(
            model: kind.model,
            messages: messages,
            temperature: kind == .oracle ? 0.4 : 0.7
        )
    }
}
