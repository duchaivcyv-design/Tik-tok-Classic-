import Foundation
import Security

/// Stores provider credentials in Keychain. Display-only profile fields stay in UserDefaults.
final class KeychainTokenStore {
    static let shared = KeychainTokenStore()
    private let service = "com.tiklite.ios12.auth"
    private let handleKey = "tiklite_user_handle"
    private let providerKey = "tiklite_auth_provider"
    private let subjectKey = "tiklite_auth_subject"

    private init() {}

    var currentHandle: String {
        get { UserDefaults.standard.string(forKey: handleKey) ?? "@khach" }
        set { UserDefaults.standard.set(newValue, forKey: handleKey) }
    }

    var provider: String { UserDefaults.standard.string(forKey: providerKey) ?? "guest" }
    var subject: String? { UserDefaults.standard.string(forKey: subjectKey) }
    var isAuthenticated: Bool { readToken() != nil && provider != "guest" }

    func saveToken(_ token: String) {
        let data = Data(token.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "provider_credential"
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        _ = SecItemAdd(attributes as CFDictionary, nil)
    }

    func readToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "provider_credential",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func signIn(handle: String, token: String, provider: String, subject: String?) {
        currentHandle = handle
        UserDefaults.standard.set(provider, forKey: providerKey)
        UserDefaults.standard.set(subject, forKey: subjectKey)
        saveToken(token)
    }

    /// Kept for the server-auth flow and compatibility with existing call sites.
    func signIn(handle: String, token: String) {
        signIn(handle: handle, token: token, provider: "server", subject: nil)
    }

    func signOut() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "provider_credential"
        ]
        SecItemDelete(query as CFDictionary)
        currentHandle = "@khach"
        UserDefaults.standard.set("@khach", forKey: "profile.handle")
        UserDefaults.standard.set("Khách", forKey: "profile.displayName")
        UserDefaults.standard.set("guest", forKey: providerKey)
        UserDefaults.standard.removeObject(forKey: subjectKey)
    }
}
