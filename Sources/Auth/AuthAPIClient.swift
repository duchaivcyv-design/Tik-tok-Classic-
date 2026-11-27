import Foundation

struct PhoneAuthResult {
    let handle: String
    let sessionToken: String
}

/// Backend contract for phone OTP. The app does not generate or reveal OTPs locally.
final class AuthAPIClient {
    static let shared = AuthAPIClient()
    private init() {}

    func sendPhoneCode(phone: String, completion: @escaping (Result<Void, Error>) -> Void) {
        perform(path: "/v1/auth/phone/send-code", payload: ["phone": phone]) { result in
            completion(result.map { _ in () })
        }
    }

    func exchangeProviderToken(
        provider: String,
        identityToken: String,
        subject: String,
        nonce: String? = nil,
        completion: @escaping (Result<PhoneAuthResult, Error>) -> Void
    ) {
        var payload = ["identity_token": identityToken, "subject": subject]
        if let nonce = nonce { payload["nonce"] = nonce }
        perform(path: "/v1/auth/\(provider)", payload: payload) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let json):
                guard let token = json["session_token"] as? String, !token.isEmpty else {
                    completion(.failure(AuthConfigurationError.invalidResponse))
                    return
                }
                completion(.success(PhoneAuthResult(handle: json["handle"] as? String ?? "@user", sessionToken: token)))
            }
        }
    }

    func verifyPhoneCode(phone: String, code: String, completion: @escaping (Result<PhoneAuthResult, Error>) -> Void) {
        perform(path: "/v1/auth/phone/verify", payload: ["phone": phone, "code": code]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let json):
                guard let token = json["session_token"] as? String, !token.isEmpty else {
                    completion(.failure(AuthConfigurationError.invalidResponse))
                    return
                }
                let handle = json["handle"] as? String ?? phone
                completion(.success(PhoneAuthResult(handle: handle, sessionToken: token)))
            }
        }
    }

    private func perform(path: String, payload: [String: String], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let baseURL = AuthConfiguration.phoneAPIBaseURL else {
            completion(.failure(AuthConfigurationError.phoneBackendMissing))
            return
        }
        let url = baseURL.appendingPathComponent(path.hasPrefix("/") ? String(path.dropFirst()) : path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload, options: [])

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error { DispatchQueue.main.async { completion(.failure(error)) }; return }
            guard let data = data, let http = response as? HTTPURLResponse else {
                DispatchQueue.main.async { completion(.failure(AuthConfigurationError.invalidResponse)) }
                return
            }
            let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
            guard (200..<300).contains(http.statusCode) else {
                let message = json["message"] as? String ?? "Máy chủ xác thực trả về HTTP \(http.statusCode)."
                DispatchQueue.main.async { completion(.failure(AuthConfigurationError.serverMessage(message))) }
                return
            }
            DispatchQueue.main.async { completion(.success(json)) }
        }.resume()
    }
}
