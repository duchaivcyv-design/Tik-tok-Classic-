// Minimal Security.framework Keychain wrapper (iOS 12.0+) for session token & handle.

import Foundation
import Security

final class KeychainTokenStore {
    static let shared = KeychainTokenStore()
    private let service = "com.tiklite.ios12.auth"
    private let handleKey = "tiklite_user_handle"

    private init() {}

    var currentHandle: String {
        get {
            return UserDefaults.standard.string(forKey: handleKey) ?? "@khach"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: handleKey)
        }
    }

    func saveToken(_ token: String) {
        let data = Data(token.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "session_token",
        ]
        SecItemDelete(query as CFDictionary)
        var attrs = query
        attrs[kSecValueData as String] = data
        SecItemAdd(attrs as CFDictionary, nil)
    }

    func readToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "session_token",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    func signIn(handle: String, token: String) {
        currentHandle = handle
        saveToken(token)
    }

    func signOut() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "session_token",
        ]
        SecItemDelete(query as CFDictionary)
        currentHandle = "@khach"
    }
}
