import Foundation
#if canImport(CoreNFC)
import CoreNFC
#endif

@MainActor
final class NFCService: NSObject {
    static let shared = NFCService()

    private var pendingPayload: String?
    private var completion: ((Result<String, Error>) -> Void)?

#if canImport(CoreNFC)
    private var readerSession: NFCNDEFReaderSession?
    private var writerSession: NFCNDEFReaderSession?
#endif

    func isAvailable() -> Bool {
#if canImport(CoreNFC)
        return NFCNDEFReaderSession.readingAvailable
#else
        return false
#endif
    }

    func writeIntention(_ payload: String, completion: @escaping (Result<String, Error>) -> Void) {
#if canImport(CoreNFC)
        guard NFCNDEFReaderSession.readingAvailable else {
            completion(.failure(NFCError.unavailable))
            return
        }
        self.pendingPayload = payload
        self.completion = completion
        let session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: false)
        session.alertMessage = "Approche un tag NFC pour y sceller ton intention"
        session.begin()
        self.writerSession = session
#else
        completion(.failure(NFCError.unavailable))
#endif
    }

    enum NFCError: Error { case unavailable, noTag, writeFailed }
}

#if canImport(CoreNFC)
extension NFCService: NFCNDEFReaderSessionDelegate {
    nonisolated func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {}

    nonisolated func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        Task { @MainActor in
            self.completion?(.failure(error))
            self.completion = nil
            self.writerSession = nil
        }
    }

    nonisolated func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        // Read-only path (not used for write)
    }

    nonisolated func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [NFCNDEFTag]) {
        guard let tag = tags.first else { return }
        Task { @MainActor in
            let payload = self.pendingPayload ?? ""
            session.connect(to: tag) { error in
                if let error {
                    Task { @MainActor in
                        self.completion?(.failure(error))
                        self.completion = nil
                        session.invalidate()
                    }
                    return
                }
                let textPayload = NFCNDEFPayload.wellKnownTypeTextPayload(
                    string: payload,
                    locale: Locale(identifier: "fr_FR")
                )
                guard let textPayload else {
                    Task { @MainActor in
                        self.completion?(.failure(NFCError.writeFailed))
                        self.completion = nil
                        session.invalidate()
                    }
                    return
                }
                let message = NFCNDEFMessage(records: [textPayload])
                tag.writeNDEF(message) { error in
                    Task { @MainActor in
                        if let error {
                            self.completion?(.failure(error))
                        } else {
                            self.completion?(.success(payload))
                        }
                        self.completion = nil
                        session.alertMessage = "Intention scellée"
                        session.invalidate()
                    }
                }
            }
        }
    }
}
#endif
