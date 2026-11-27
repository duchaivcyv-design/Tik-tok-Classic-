import AuthenticationServices
import CommonCrypto
import Foundation
import Security
import UIKit

@available(iOS 13.0, *)
final class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    var completion: ((Result<(handle: String, displayName: String, subject: String, identityToken: String, nonce: String), Error>) -> Void)?
    private weak var presentingViewController: UIViewController?
    private var currentNonce = ""

    func start(from viewController: UIViewController) {
        presentingViewController = viewController
        guard let nonce = Self.randomNonce() else {
            finish(.failure(AuthConfigurationError.serverMessage("Không tạo được nonce bảo mật cho Apple Sign In.")))
            return
        }
        currentNonce = nonce
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = Self.sha256(currentNonce)

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        presentingViewController?.view.window ?? UIApplication.shared.keyWindow ?? UIWindow(frame: UIScreen.main.bounds)
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = credential.identityToken,
              let identityToken = String(data: tokenData, encoding: .utf8) else {
            finish(.failure(AuthConfigurationError.invalidResponse))
            return
        }
        let nameParts = [credential.fullName?.givenName, credential.fullName?.familyName].compactMap { $0 }
        let displayName = nameParts.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        let handle: String
        if let email = credential.email, let prefix = email.split(separator: "@").first {
            handle = "@" + prefix.lowercased()
        } else {
            handle = "@apple_" + String(credential.user.prefix(6)).lowercased()
        }
        finish(.success((handle: handle, displayName: displayName, subject: credential.user, identityToken: identityToken, nonce: currentNonce)))
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        finish(.failure(error))
    }

    private func finish(_ result: Result<(handle: String, displayName: String, subject: String, identityToken: String, nonce: String), Error>) {
        DispatchQueue.main.async {
            self.completion?(result)
            self.completion = nil
        }
    }

    private static func randomNonce(length: Int = 32) -> String? {
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        while result.count < length {
            var random: UInt8 = 0
            guard SecRandomCopyBytes(kSecRandomDefault, 1, &random) == errSecSuccess else { return nil }
            if Int(random) < charset.count { result.append(charset[Int(random)]) }
        }
        return result
    }

    private static func sha256(_ value: String) -> String {
        let input = Array(value.utf8)
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        _ = CC_SHA256(input, CC_LONG(input.count), &digest)
        return Data(digest).map { String(format: "%02x", $0) }.joined()
    }
}
