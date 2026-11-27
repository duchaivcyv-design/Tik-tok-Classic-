// Merged from cloudinary/video_feed_ios VideoPlayerService (LRU Pool)
// + dks333/Tiktok-Clone VideoPlayerManager (AVQueuePlayer + AVPlayerLooper).

import AVFoundation
import Foundation

final class ManagedPlayerEntry {
    let videoId: String
    let queuePlayer: AVQueuePlayer
    let looper: AVPlayerLooper?
    let loader: CacheableAssetLoader?

    init(video: LiteVideoItem) {
        self.videoId = video.id
        let item: AVPlayerItem
        if video.isHLS {
            self.loader = nil
            item = AVPlayerItem(url: video.streamURL)
        } else {
            let assetLoader = CacheableAssetLoader(remoteURL: video.streamURL)
            self.loader = assetLoader
            item = AVPlayerItem(asset: assetLoader.makeAsset())
        }

        NetworkAdaptiveEngine.shared.apply(to: item)
        let player = AVQueuePlayer(playerItem: item)
        player.automaticallyWaitsToMinimizeStalling = true
        self.queuePlayer = player
        self.looper = AVPlayerLooper(player: player, templateItem: item)
    }

    func tearDown() {
        queuePlayer.pause()
        looper?.disableLooping()
        loader?.cancel()
    }
}

final class VideoPlayerPool {
    static let shared = VideoPlayerPool()

    private let maxPoolSize = 5
    private var entries: [String: ManagedPlayerEntry] = [:]
    private var lruOrder: [String] = []

    private init() {}

    func playerEntry(for video: LiteVideoItem) -> ManagedPlayerEntry {
        if let existing = entries[video.id] {
            touchLRU(video.id)
            return existing
        }
        return createEntry(for: video)
    }

    func preload(video: LiteVideoItem) {
        guard entries[video.id] == nil else { return }
        _ = createEntry(for: video)
    }

    func pauseAll(except activeId: String? = nil) {
        for (id, entry) in entries where id != activeId {
            entry.queuePlayer.pause()
        }
    }

    func trimMemory() {
        while lruOrder.count > 2 {
            let oldest = lruOrder.removeFirst()
            entries[oldest]?.tearDown()
            entries.removeValue(forKey: oldest)
        }
    }

    private func createEntry(for video: LiteVideoItem) -> ManagedPlayerEntry {
        let entry = ManagedPlayerEntry(video: video)
        entries[video.id] = entry
        lruOrder.append(video.id)

        if lruOrder.count > maxPoolSize {
            let evicted = lruOrder.removeFirst()
            entries[evicted]?.tearDown()
            entries.removeValue(forKey: evicted)
        }
        return entry
    }

    private func touchLRU(_ id: String) {
        if let idx = lruOrder.firstIndex(of: id) {
            lruOrder.remove(at: idx)
            lruOrder.append(id)
        }
    }
}
