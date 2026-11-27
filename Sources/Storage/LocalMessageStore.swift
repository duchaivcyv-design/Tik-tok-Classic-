import Foundation

struct LocalChatMessage: Codable {
    let id: String
    let author: String
    let text: String
    let timestamp: Date
}

/// Local conversation storage for demo mode. It is not a remote messaging service.
final class LocalMessageStore {
    static let shared = LocalMessageStore()
    private let defaults = UserDefaults.standard
    private init() {}

    func messages(for peer: String) -> [LocalChatMessage] {
        guard let data = defaults.data(forKey: key(for: peer)),
              let values = try? JSONDecoder().decode([LocalChatMessage].self, from: data) else { return [] }
        return values
    }

    func append(_ message: LocalChatMessage, for peer: String) {
        var values = messages(for: peer)
        values.append(message)
        if let data = try? JSONEncoder().encode(values) {
            defaults.set(data, forKey: key(for: peer))
        }
    }

    func lastMessage(for peer: String) -> LocalChatMessage? { messages(for: peer).last }

    private func key(for peer: String) -> String {
        "tiklite.local.chat." + peer.lowercased()
    }
}
