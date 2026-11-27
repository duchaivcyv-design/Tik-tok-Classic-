import Foundation

/// User-facing preferences persisted locally. These preferences do not imply
/// that server-side privacy, notification or recommendation controls exist.
final class AppSettings {
    static let shared = AppSettings()
    private let defaults = UserDefaults.standard

    private init() {}

    private func bool(_ key: String, fallback: Bool) -> Bool {
        guard defaults.object(forKey: key) != nil else { return fallback }
        return defaults.bool(forKey: key)
    }

    var autoplay: Bool {
        get { bool("settings.autoplay", fallback: true) }
        set { defaults.set(newValue, forKey: "settings.autoplay") }
    }

    var dataSaver: Bool {
        get { bool("settings.dataSaver", fallback: false) }
        set {
            defaults.set(newValue, forKey: "settings.dataSaver")
            NetworkAdaptiveEngine.shared.forceDataSaverMode = newValue
        }
    }

    var privateAccount: Bool {
        get { bool("settings.privateAccount", fallback: false) }
        set { defaults.set(newValue, forKey: "settings.privateAccount") }
    }

    var allowComments: Bool {
        get { bool("settings.allowComments", fallback: true) }
        set { defaults.set(newValue, forKey: "settings.allowComments") }
    }

    var allowMessages: Bool {
        get { bool("settings.allowMessages", fallback: true) }
        set { defaults.set(newValue, forKey: "settings.allowMessages") }
    }

    var saveToPhotos: Bool {
        get { bool("settings.saveToPhotos", fallback: false) }
        set { defaults.set(newValue, forKey: "settings.saveToPhotos") }
    }

    var wifiOnlyDownloads: Bool {
        get { bool("settings.wifiOnlyDownloads", fallback: true) }
        set { defaults.set(newValue, forKey: "settings.wifiOnlyDownloads") }
    }

    var reducedMotion: Bool {
        get { bool("settings.reducedMotion", fallback: false) }
        set { defaults.set(newValue, forKey: "settings.reducedMotion") }
    }

    var pushNotifications: Bool {
        get { bool("settings.pushNotifications", fallback: true) }
        set { defaults.set(newValue, forKey: "settings.pushNotifications") }
    }

    var recommendationPersonalization: Bool {
        get { bool("settings.personalization", fallback: true) }
        set { defaults.set(newValue, forKey: "settings.personalization") }
    }

    var preferredQuality: String {
        get { defaults.string(forKey: "settings.quality") ?? "Tự động" }
        set { defaults.set(newValue, forKey: "settings.quality") }
    }
}

final class UserProfileStore {
    static let shared = UserProfileStore()
    private let defaults = UserDefaults.standard

    private init() {}

    var handle: String {
        get { defaults.string(forKey: "profile.handle") ?? KeychainTokenStore.shared.currentHandle }
        set { defaults.set(newValue, forKey: "profile.handle") }
    }

    var displayName: String {
        get {
            if let value = defaults.string(forKey: "profile.displayName") { return value }
            return handle == "@khach" ? "Khách" : handle.replacingOccurrences(of: "@", with: "")
        }
        set { defaults.set(newValue, forKey: "profile.displayName") }
    }

    var bio: String {
        get { defaults.string(forKey: "profile.bio") ?? "" }
        set { defaults.set(newValue, forKey: "profile.bio") }
    }

    var avatarURL: URL? {
        get { defaults.string(forKey: "profile.avatarURL").flatMap(URL.init(string:)) }
        set { defaults.set(newValue?.absoluteString, forKey: "profile.avatarURL") }
    }

    var localAvatarURL: URL? {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile-avatar.jpg")
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func saveAvatar(_ image: UIImage) throws {
        guard let data = image.jpegData(compressionQuality: 0.86) else {
            throw NSError(domain: "TikLite.Profile", code: 1, userInfo: [NSLocalizedDescriptionKey: "Không thể xử lý ảnh này."])
        }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile-avatar.jpg")
        try data.write(to: url, options: .atomic)
        avatarURL = nil
    }
}
