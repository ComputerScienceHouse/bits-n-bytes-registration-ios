import Foundation

enum RegistrationService {

    // TODO: Replace with your actual endpoint URL
    static let endpointURL = URL(string: "https://your-api-endpoint.com/register")!

    private struct Payload: Encodable {
        let nfc_id: String
        let name: String
        let email: String
        let phone: String
        let disable_camera: Bool
    }

    static func submit(
        nfcID: String,
        name: String,
        email: String,
        phone: String,
        disableCamera: Bool
    ) async throws {
        var request = URLRequest(url: endpointURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            Payload(nfc_id: nfcID, name: name, email: email, phone: phone, disable_camera: disableCamera)
        )

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            throw RegistrationError.badResponse(code)
        }
    }

    enum RegistrationError: LocalizedError {
        case badResponse(Int)
        var errorDescription: String? {
            if case .badResponse(let code) = self {
                return "Server returned status \(code)."
            }
            return nil
        }
    }
}
