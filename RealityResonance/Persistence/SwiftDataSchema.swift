import Foundation
import SwiftData

@Model
final class JournalEntry {
    var id: UUID
    var date: Date
    var kindRaw: String
    var bodyText: String
    var voiceTranscript: String?
    var latitude: Double?
    var longitude: Double?
    var nfcTagUID: String?

    init(
        id: UUID = UUID(),
        date: Date = .now,
        kind: JournalEntryKind = .intention,
        bodyText: String = "",
        voiceTranscript: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        nfcTagUID: String? = nil
    ) {
        self.id = id
        self.date = date
        self.kindRaw = kind.rawValue
        self.bodyText = bodyText
        self.voiceTranscript = voiceTranscript
        self.latitude = latitude
        self.longitude = longitude
        self.nfcTagUID = nfcTagUID
    }

    var kind: JournalEntryKind {
        get { JournalEntryKind(rawValue: kindRaw) ?? .intention }
        set { kindRaw = newValue.rawValue }
    }
}

enum JournalEntryKind: String, CaseIterable {
    case intention
    case synchronicity
    case insight

    var label: String {
        switch self {
        case .intention: return "Intention"
        case .synchronicity: return "Synchronicité"
        case .insight: return "Insight"
        }
    }

    var symbol: String {
        switch self {
        case .intention: return "sparkle"
        case .synchronicity: return "infinity"
        case .insight: return "lightbulb.max"
        }
    }
}

@Model
final class RitualSession {
    var id: UUID
    var startedAt: Date
    var endedAt: Date?
    var coherenceScore: Double?
    var avgHRV: Double?
    var frequencyHz: Double?
    var releaseCompleted: Bool

    init(
        id: UUID = UUID(),
        startedAt: Date = .now,
        endedAt: Date? = nil,
        coherenceScore: Double? = nil,
        avgHRV: Double? = nil,
        frequencyHz: Double? = nil,
        releaseCompleted: Bool = false
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.coherenceScore = coherenceScore
        self.avgHRV = avgHRV
        self.frequencyHz = frequencyHz
        self.releaseCompleted = releaseCompleted
    }
}

@Model
final class OracleAttempt {
    var id: UUID
    var date: Date
    var question: String
    var directionRaw: String
    var bitsCount: Int
    var positiveBits: Int
    var zScore: Double

    init(
        id: UUID = UUID(),
        date: Date = .now,
        question: String,
        direction: OracleDirection = .yes,
        bitsCount: Int = 0,
        positiveBits: Int = 0,
        zScore: Double = 0
    ) {
        self.id = id
        self.date = date
        self.question = question
        self.directionRaw = direction.rawValue
        self.bitsCount = bitsCount
        self.positiveBits = positiveBits
        self.zScore = zScore
    }

    var direction: OracleDirection {
        get { OracleDirection(rawValue: directionRaw) ?? .yes }
        set { directionRaw = newValue.rawValue }
    }
}

enum OracleDirection: String, CaseIterable {
    case yes
    case no

    var label: String {
        switch self {
        case .yes: return "Oui — biaiser vers 1"
        case .no: return "Non — biaiser vers 0"
        }
    }
}
