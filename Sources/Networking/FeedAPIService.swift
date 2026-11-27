// Lightweight URLSession JSON Feed loader (iOS 12.0+, zero async/await or Alamofire)
// Falls back cleanly to bundled sampleFeed when offline or endpoint is not configured.

import Foundation

final class FeedAPIService {
    static let shared = FeedAPIService()

    /// Replace with your production JSON endpoint returning [LiteVideoItem]
    var endpointURL: URL? = nil

    private let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 8
        cfg.requestCachePolicy = .returnCacheDataElseLoad
        return URLSession(configuration: cfg)
    }()

    private init() {}

    func fetchFeed(page: Int, completion: @escaping ([LiteVideoItem]) -> Void) {
        guard let baseURL = endpointURL,
              var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            DispatchQueue.main.async {
                completion(LiteVideoItem.sampleFeed(page: page))
            }
            return
        }

        components.queryItems = [URLQueryItem(name: "page", value: String(page))]
        guard let url = components.url else {
            DispatchQueue.main.async { completion(LiteVideoItem.sampleFeed(page: page)) }
            return
        }

        session.dataTask(with: url) { data, response, error in
            if error == nil,
               let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode),
               let data = data,
               let decoded = try? JSONDecoder().decode([LiteVideoItem].self, from: data),
               !decoded.isEmpty {
                DispatchQueue.main.async { completion(decoded) }
            } else {
                DispatchQueue.main.async { completion(LiteVideoItem.sampleFeed(page: page)) }
            }
        }.resume()
    }
}
