import CoreNFC
import Foundation

class NFCManager: NSObject {
    private var session: NFCTagReaderSession?
    private var completion: ((Result<String, Error>) -> Void)?

    func scan(completion: @escaping (Result<String, Error>) -> Void) {
        guard NFCTagReaderSession.readingAvailable else {
            completion(.failure(NFCError.notAvailable))
            return
        }
        self.completion = completion
        session = NFCTagReaderSession(pollingOption: [.iso14443, .iso15693], delegate: self, queue: nil)
        session?.alertMessage = "Hold your token near the top of your iPhone."
        session?.begin()
    }

    enum NFCError: LocalizedError {
        case notAvailable
        case cancelled
        case unsupportedTag
        case noTags

        var errorDescription: String? {
            switch self {
            case .notAvailable: return "NFC is not available on this device."
            case .cancelled:    return "NFC scan was cancelled."
            case .unsupportedTag: return "This tag type is not supported."
            case .noTags:       return "No tag was detected."
            }
        }
    }
}

extension NFCManager: NFCTagReaderSessionDelegate {
    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        if let readerError = error as? NFCReaderError,
           readerError.code == .readerSessionInvalidationErrorUserCanceled {
            finish(.failure(NFCError.cancelled))
        } else {
            finish(.failure(error))
        }
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard let tag = tags.first else {
            session.invalidate(errorMessage: "No tag detected.")
            finish(.failure(NFCError.noTags))
            return
        }

        session.connect(to: tag) { [weak self] error in
            if let error = error {
                session.invalidate(errorMessage: "Connection failed.")
                self?.finish(.failure(error))
                return
            }

            let identifier: Data
            switch tag {
            case .iso7816(let t):   identifier = t.identifier
            case .miFare(let t):    identifier = t.identifier
            case .iso15693(let t):  identifier = t.identifier
            case .feliCa(let t):    identifier = t.currentIDm
            @unknown default:
                session.invalidate(errorMessage: "Unsupported tag.")
                self?.finish(.failure(NFCError.unsupportedTag))
                return
            }

            let hexID = identifier.map { String(format: "%02X", $0) }.joined()
            session.alertMessage = "Token scanned!"
            session.invalidate()
            self?.finish(.success(hexID))
        }
    }

    private func finish(_ result: Result<String, Error>) {
        completion?(result)
        completion = nil
    }
}
