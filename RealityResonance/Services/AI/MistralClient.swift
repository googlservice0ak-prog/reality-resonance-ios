import Foundation

struct MistralChatMessage: Codable, Hashable {
    let role: String
    let content: String

    static func system(_ s: String) -> MistralChatMessage { .init(role: "system", content: s) }
    static func user(_ s: String) -> MistralChatMessage { .init(role: "user", content: s) }
    static func assistant(_ s: String) -> MistralChatMessage { .init(role: "assistant", content: s) }
}

struct MistralChatRequest: Codable {
    let model: String
    let messages: [MistralChatMessage]
    let temperature: Double?
    let max_tokens: Int?
    let stream: Bool?
}

struct MistralChatChoice: Codable {
    let index: Int
    let message: MistralChatMessage
    let finish_reason: String?
}

struct MistralChatResponse: Codable {
    let id: String?
    let object: String?
    let model: String?
    let choices: [MistralChatChoice]
}

enum MistralError: Error, LocalizedError {
    case missingKey
    case httpError(Int, String)
    case decodingError(String)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .missingKey: return "Aucune clé Mistral configurée. Va dans Réglages."
        case .httpError(let code, let body): return "Mistral HTTP \(code): \(body)"
        case .decodingError(let s): return "Décodage : \(s)"
        case .transport(let e): return "Réseau : \(e.localizedDescription)"
        }
    }
}

actor MistralClient {
    static let shared = MistralClient()

    private let baseURL = URL(string: "https://api.mistral.ai")!
    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 300
        session = URLSession(configuration: config)
    }

    func chat(model: String, messages: [MistralChatMessage], temperature: Double = 0.7, maxTokens: Int = 1024) async throws -> String {
        guard let key = KeychainStore.shared.read(.mistralAPIKey), !key.isEmpty else {
            throw MistralError.missingKey
        }
        let url = baseURL.appendingPathComponent("v1/chat/completions")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = MistralChatRequest(
            model: model,
            messages: messages,
            temperature: temperature,
            max_tokens: maxTokens,
            stream: false
        )
        req.httpBody = try JSONEncoder().encode(body)

        do {
            let (data, resp) = try await session.data(for: req)
            guard let http = resp as? HTTPURLResponse else {
                throw MistralError.transport(URLError(.badServerResponse))
            }
            guard (200..<300).contains(http.statusCode) else {
                let bodyStr = String(data: data, encoding: .utf8) ?? ""
                throw MistralError.httpError(http.statusCode, bodyStr)
            }
            do {
                let decoded = try JSONDecoder().decode(MistralChatResponse.self, from: data)
                guard let first = decoded.choices.first else {
                    throw MistralError.decodingError("Réponse vide")
                }
                return first.message.content
            } catch let mistralError as MistralError {
                throw mistralError
            } catch {
                throw MistralError.decodingError(error.localizedDescription)
            }
        } catch let mistralError as MistralError {
            throw mistralError
        } catch {
            throw MistralError.transport(error)
        }
    }
}

enum MistralModel: String {
    case confidant = "mistral-medium-latest"
    case oracle = "magistral-medium-latest"
    case small = "mistral-small-latest"
    case ministralFast = "ministral-3b-latest"
}
