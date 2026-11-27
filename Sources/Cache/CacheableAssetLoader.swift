// Adapted from dks333/Tiktok-Clone VideoPlayerView + CachingPlayerItem pattern
// Streams remote MP4 via AVAssetResourceLoaderDelegate & saves to VideoCacheManager.

import AVFoundation
import Foundation

final class CacheableAssetLoader: NSObject, AVAssetResourceLoaderDelegate, URLSessionDataDelegate {
    private static let customScheme = "tiklite-cache"

    private let originalURL: URL
    private let queue = DispatchQueue(label: "com.tiklite.assetloader")
    private var session: URLSession?
    private var dataTask: URLSessionDataTask?
    private var response: HTTPURLResponse?
    private var downloadedData = Data()
    private var pendingRequests: [AVAssetResourceLoadingRequest] = []

    init(remoteURL: URL) {
        self.originalURL = remoteURL
        super.init()
    }

    func makeAsset() -> AVURLAsset {
        if VideoCacheManager.shared.cachedData(for: originalURL) != nil {
            let fileURL = VideoCacheManager.shared.cacheFileURL(for: originalURL)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                return AVURLAsset(url: fileURL)
            }
        }

        var components = URLComponents(url: originalURL, resolvingAgainstBaseURL: false)
        components?.scheme = Self.customScheme
        let assetURL = components?.url ?? originalURL
        let asset = AVURLAsset(url: assetURL)
        asset.resourceLoader.setDelegate(self, queue: queue)
        return asset
    }

    func cancel() {
        queue.async { [weak self] in
            self?.dataTask?.cancel()
            self?.session?.invalidateAndCancel()
            self?.pendingRequests.removeAll()
        }
    }

    func resourceLoader(
        _ resourceLoader: AVAssetResourceLoader,
        shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest
    ) -> Bool {
        if dataTask == nil {
            let config = URLSessionConfiguration.default
            config.requestCachePolicy = .reloadIgnoringLocalCacheData
            session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
            dataTask = session?.dataTask(with: originalURL)
            dataTask?.resume()
        }
        pendingRequests.append(loadingRequest)
        processPendingRequests()
        return true
    }

    func resourceLoader(
        _ resourceLoader: AVAssetResourceLoader,
        didCancel loadingRequest: AVAssetResourceLoadingRequest
    ) {
        pendingRequests.removeAll { $0 === loadingRequest }
    }

    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive response: URLResponse,
        completionHandler: @escaping (URLSession.ResponseDisposition) -> Void
    ) {
        queue.async { [weak self] in
            self?.response = response as? HTTPURLResponse
            self?.processPendingRequests()
        }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        queue.async { [weak self] in
            self?.downloadedData.append(data)
            self?.processPendingRequests()
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        queue.async { [weak self] in
            guard let self = self, error == nil, !self.downloadedData.isEmpty else { return }
            VideoCacheManager.shared.store(self.downloadedData, for: self.originalURL)
            self.processPendingRequests()
        }
    }

    private func processPendingRequests() {
        pendingRequests.removeAll { request in
            if let infoRequest = request.contentInformationRequest, let resp = response {
                infoRequest.contentType = "public.mpeg-4"
                infoRequest.isByteRangeAccessSupported = true
                infoRequest.contentLength = resp.expectedContentLength > 0
                    ? resp.expectedContentLength
                    : Int64(downloadedData.count)
            }
            guard let dataRequest = request.dataRequest else { return false }
            let startOffset = Int(dataRequest.currentOffset)
            guard downloadedData.count > startOffset else { return false }

            let available = downloadedData.count - startOffset
            let requested = min(available, dataRequest.requestedLength)
            let chunk = downloadedData.subdata(in: startOffset..<(startOffset + requested))
            dataRequest.respond(with: chunk)

            let endOffset = Int(dataRequest.requestedOffset) + dataRequest.requestedLength
            if startOffset + requested >= endOffset {
                request.finishLoading()
                return true
            }
            return false
        }
    }
}
