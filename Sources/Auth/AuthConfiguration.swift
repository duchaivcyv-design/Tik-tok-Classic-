import Foundation

/// Fill these keys in Resources/Info.plist (or in a private build configuration).
/// Phone verification deliberately fails closed when no backend is configured.
enum AuthConfiguration {
    static var googleClientID: String {
        (Bundle.main.object(forInfoDictionaryKey: "TikLiteGoogleClientID") as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static var googleRedirectURI: String {
        let configured = (Bundle.main.object(forInfoDictionaryKey: "TikLiteGoogleRedirectURI") as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !configured.isEmpty { return configured }
        let clientID = googleClientID
        guard let suffix = clientID.components(separatedBy: ".apps.googleusercontent.com").first,
              !suffix.isEmpty else { return "" }
        return "com.googleusercontent.apps.\(suffix):/oauth2redirect"
    }

    static var phoneAPIBaseURL: URL? {
        let value = (Bundle.main.object(forInfoDictionaryKey: "TikLiteAuthAPIBaseURL") as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty, let url = URL(string: value), url.scheme == "https" else { return nil }
        return url
    }
}

enum AuthConfigurationError: LocalizedError {
    case googleClientIDMissing
    case phoneBackendMissing
    case invalidResponse
    case serverMessage(String)

    var errorDescription: String? {
        switch self {
        case .googleClientIDMissing:
            return "Chưa cấu hình TikLiteGoogleClientID trong Info.plist. Hãy thêm OAuth Client ID loại iOS/Web phù hợp trong Google Cloud Console."
        case .phoneBackendMissing:
            return "Đăng nhập số điện thoại cần máy chủ OTP. Hãy cấu hình TikLiteAuthAPIBaseURL; ứng dụng không tạo mã OTP giả trên thiết bị."
        case .invalidResponse:
            return "Máy chủ trả về dữ liệu không hợp lệ."
        case .serverMessage(let message):
            return message
        }
    }
}
