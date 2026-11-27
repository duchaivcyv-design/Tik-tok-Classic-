// Adapted from dks333/Tiktok-Clone VideoCacheManager.swift
// Fixed for iOS 12.0+: replaced CryptoKit (iOS 13+) with CommonCrypto CC_SHA256
// and added automatic LRU disk eviction (150 MB cap).

import CommonCrypto
import Foundation

final class VideoCacheManager {
    static let shared = VideoCacheManager()

    private let memoryCache = NSCache<NSString, NSData>()
    private let fileManager = FileManager.default
    private let ioQueue = DispatchQueue(label: "com.tiklite.videocache.io", qos: .utility)
    private let cacheDirectory: URL
    private let maxDiskBytes: Int64 = 150 * 1024 * 1024

    private init() {
        memoryCache.countLimit = 12
        memoryCache.totalCostLimit = 24 * 1024 * 1024

        let base = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        cacheDirectory = base.appendingPathComponent("TikLiteVideoCache", isDirectory: true)
        if !fileManager.fileExists(atPath: cacheDirectory.path) {
            try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        }
    }

    func cacheFileURL(for remoteURL: URL) -> URL {
        let hash = sha256Hex(remoteURL.absoluteString)
        let ext = remoteURL.pathExtension.isEmpty ? "mp4" : remoteURL.pathExtension
        return cacheDirectory.appendingPathComponent("\(hash).\(ext)")
    }

    func cachedFileURL(for remoteURL: URL) -> URL? {
        let url = cacheFileURL(for: remoteURL)
        return fileManager.fileExists(atPath: url.path) ? url : nil
    }

    func cachedData(for remoteURL: URL) -> Data? {
        let key = sha256Hex(remoteURL.absoluteString) as NSString
        if let mem = memoryCache.object(forKey: key) {
            return mem as Data
        }
        let diskURL = cacheFileURL(for: remoteURL)
        guard let data = try? Data(contentsOf: diskURL, options: .mappedIfSafe) else {
            return nil
        }
        memoryCache.setObject(data as NSData, forKey: key, cost: data.count)
        return data
    }

    func store(_ data: Data, for remoteURL: URL) {
        let key = sha256Hex(remoteURL.absoluteString) as NSString
        memoryCache.setObject(data as NSData, forKey: key, cost: data.count)

        let diskURL = cacheFileURL(for: remoteURL)
        ioQueue.async { [weak self] in
            guard let self = self else { return }
            try? data.write(to: diskURL, options: .atomic)
            self.evictDiskIfNeeded()
        }
    }

    func currentDiskUsageMB() -> Double {
        guard let urls = try? fileManager.contentsOfDirectory(
            at: cacheDirectory,
            includingPropertiesForKeys: [.fileSizeKey],
            options: .skipsHiddenFiles
        ) else { return 0 }

        var total: Int64 = 0
        for url in urls {
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            total += Int64(size)
        }
        return Double(total) / (1024.0 * 1024.0)
    }

    func clearAllCache(completion: (() -> Void)? = nil) {
        memoryCache.removeAllObjects()
        ioQueue.async { [weak self] in
            guard let self = self else { return }
            if let urls = try? self.fileManager.contentsOfDirectory(at: self.cacheDirectory, includingPropertiesForKeys: nil) {
                for url in urls { try? self.fileManager.removeItem(at: url) }
            }
            DispatchQueue.main.async { completion?() }
        }
    }

    func clearMemoryOnly() {
        memoryCache.removeAllObjects()
    }

    private func evictDiskIfNeeded() {
        let keys: [URLResourceKey] = [.fileSizeKey, .contentAccessDateKey]
        guard let urls = try? fileManager.contentsOfDirectory(
            at: cacheDirectory,
            includingPropertiesForKeys: keys,
            options: .skipsHiddenFiles
        ) else { return }

        var totalBytes: Int64 = 0
        var entries: [(url: URL, size: Int64, accessed: Date)] = []

        for url in urls {
            guard let values = try? url.resourceValues(forKeys: Set(keys)),
                  let size = values.fileSize else { continue }
            let accessed = values.contentAccessDate ?? Date.distantPast
            totalBytes += Int64(size)
            entries.append((url, Int64(size), accessed))
        }

        guard totalBytes > maxDiskBytes else { return }
        entries.sort { $0.accessed < $1.accessed }

        for entry in entries {
            try? fileManager.removeItem(at: entry.url)
            totalBytes -= entry.size
            if totalBytes <= maxDiskBytes { break }
        }
    }

    private func sha256Hex(_ input: String) -> String {
        let data = Data(input.utf8)
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes { bytes in
            _ = CC_SHA256(bytes.baseAddress, CC_LONG(data.count), &digest)
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
