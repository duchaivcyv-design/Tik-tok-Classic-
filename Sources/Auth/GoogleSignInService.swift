import AuthenticationServices
import CommonCrypto
import Foundation
import SafariServices
import Security
import UIKit

struct GoogleAccount {
    let subject: String
    let email: String
    let displayName: String
    let idToken: String
}

/// Google OAuth 2.0 Authorization Code + PKCE. The app never embeds a client secret.
final class GoogleSignInService: NSObject {
    var completion: ((Result<GoogleAccount, Error>) -> Void)?
    private var authSession: AnyObject?
    private var verifier = ""
    private var state = ""
    private var redirectURI = AuthConfiguration.googleRedirectURI

    func start() {
        guard !AuthConfiguration.googleClientID.isEmpty else {
            finish(.failure(AuthConfigurationError.googleClientIDMissing))
            return
        }
        verifier = Self.randomURLSafeString(length: 64)
        state = Self.randomURLSafeString(length: 32)
        let challenge = Self.sha256Base64URL(verifier)

        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: AuthConfiguration.googleClientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "openid email profile"),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "prompt", value: "select_account")
        ]
        guard let url = components.url,
              let scheme = URL(string: redirectURI)?.scheme else {
            finish(.failure(AuthConfigurationError.invalidResponse))
            return
        }

        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: scheme) { [weak self] callbackURL, error in
            guard let self = self else { return }
            if let error = error {
                self.finish(.failure(error))
                return
            }
            guard let callbackURL = callbackURL,
                  let callback = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false) else {
                self.finish(.failure(AuthConfigurationError.serverMessage("Phản hồi OAuth không hợp lệ.")))
                return
            }
            var callbackItems = callback.queryItems ?? []
            if let fragment = callback.percentEncodedFragment,
               let fragmentComponents = URLComponents(string: "?\(fragment)") {
                callbackItems.append(contentsOf: fragmentComponents.queryItems ?? [])
            }
            guard let returnedState = callbackItems.first(where: { $0.name == "state" })?.value,
                  returnedState == self.state else {
                self.finish(.failure(AuthConfigurationError.serverMessage("Phản hồi OAuth không hợp lệ hoặc state không khớp.")))
                return
            }
            if let providerError = callbackItems.first(where: { $0.name == "error" })?.value {
                self.finish(.failure(AuthConfigurationError.serverMessage("Google từ chối đăng nhập: \(providerError)")))
                return
            }
            guard let code = callbackItems.first(where: { $0.name == "code" })?.value else {
                self.finish(.failure(AuthConfigurationError.invalidResponse))
                return
            }
            self.exchange(code: code)
        }

        if #available(iOS 13.0, *) {
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
        }
        authSession = session
        if !session.start() {
            finish(.failure(AuthConfigurationError.serverMessage("Không thể mở cửa sổ đăng nhập Google.")))
        }
    }

    func cancel() {
        if let session = authSession as? ASWebAuthenticationSession {
            session.cancel()
        }
        authSession = nil
    }

    private func exchange(code: String) {
        var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let fields = [
            "client_id": AuthConfiguration.googleClientID,
            "code": code,
            "code_verifier": verifier,
            "grant_type": "authorization_code",
            "redirect_uri": redirectURI
        ]
        request.httpBody = Self.formEncode(fields).data(using: .utf8)

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            if let error = error { self.finish(.failure(error)); return }
            guard let data = data,
                  let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let accessToken = json["access_token"] as? String else {
                self.finish(.failure(AuthConfigurationError.serverMessage("Không đổi được mã OAuth thành access token. Kiểm tra cấu hình OAuth trong Google Cloud Console.")))
                return
            }
            guard let idToken = json["id_token"] as? String, !idToken.isEmpty else {
                self.finish(.failure(AuthConfigurationError.serverMessage("Google không trả về OpenID ID token. Kiểm tra scope openid và loại OAuth Client ID.")))
                return
            }
            self.fetchAccount(accessToken: accessToken, idToken: idToken)
        }.resume()
    }

    private func fetchAccount(accessToken: String, idToken: String) {
        var request = URLRequest(url: URL(string: "https://www.googleapis.com/oauth2/v3/userinfo")!)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            if let error = error { self.finish(.failure(error)); return }
            guard let data = data,
                  let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let subject = json["sub"] as? String,
                  let email = json["email"] as? String,
                  (json["email_verified"] as? Bool ?? false) else {
                self.finish(.failure(AuthConfigurationError.serverMessage("Google không trả về hồ sơ tài khoản hợp lệ.")))
                return
            }
            let account = GoogleAccount(
                subject: subject,
                email: email,
                displayName: json["name"] as? String ?? email,
                idToken: idToken
            )
            self.finish(.success(account))
        }.resume()
    }

    private func finish(_ result: Result<GoogleAccount, Error>) {
        DispatchQueue.main.async {
            self.authSession = nil
            self.completion?(result)
            self.completion = nil
        }
    }

    private static func randomURLSafeString(length: Int) -> String {
        let alphabet = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        var output = ""
        while output.count < length {
            var bytes = [UInt8](repeating: 0, count: length)
            let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
            guard status == errSecSuccess else {
                let fallback = String(repeating: UUID().uuidString.replacingOccurrences(of: "-", with: ""), count: 2)
                return String(fallback.prefix(length))
            }
            for byte in bytes where Int(byte) < alphabet.count {
                output.append(alphabet[Int(byte)])
                if output.count == length { break }
            }
        }
        return output
    }

    private static func sha256Base64URL(_ value: String) -> String {
        let input = Array(value.utf8)
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        _ = CC_SHA256(input, CC_LONG(input.count), &digest)
        return Data(digest).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static func formEncode(_ values: [String: String]) -> String {
        var components = URLComponents()
        components.queryItems = values.map { URLQueryItem(name: $0.key, value: $0.value) }
        return components.percentEncodedQuery ?? ""
    }
}

@available(iOS 13.0, *)
extension GoogleSignInService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) { return window }
        return UIApplication.shared.keyWindow ?? UIWindow(frame: UIScreen.main.bounds)
    }
}
