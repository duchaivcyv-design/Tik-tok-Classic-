import UIKit

/// Small URLSession-backed image view with an in-memory cache and reuse safety.
/// No third-party image framework is required.
final class RemoteImageView: UIImageView {
    private static let imageCache = NSCache<NSString, UIImage>()
    private var representedURL: URL?
    private var request: URLSessionDataTask?

    func setImage(url: URL?, placeholder: UIImage? = UIImage(named: "AvatarDefault")) {
        request?.cancel()
        request = nil
        representedURL = url
        image = placeholder
        guard let url = url else { return }

        let key = url.absoluteString as NSString
        if let cached = RemoteImageView.imageCache.object(forKey: key) {
            image = cached
            return
        }

        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 12
        self.request = URLSession.shared.dataTask(with: request) { [weak self] data, response, _ in
            guard let data = data,
                  let response = response as? HTTPURLResponse,
                  (200..<300).contains(response.statusCode),
                  let decoded = UIImage(data: data) else { return }
            RemoteImageView.imageCache.setObject(decoded, forKey: key, cost: data.count)
            DispatchQueue.main.async {
                guard let self = self, self.representedURL == url else { return }
                self.image = decoded
            }
        }
        self.request?.resume()
    }

    func resetForReuse() {
        request?.cancel()
        request = nil
        representedURL = nil
        image = UIImage(named: "AvatarDefault")
    }
}

final class AvatarView: RemoteImageView {
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = min(bounds.width, bounds.height) / 2
        clipsToBounds = true
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.75).cgColor
    }
}
