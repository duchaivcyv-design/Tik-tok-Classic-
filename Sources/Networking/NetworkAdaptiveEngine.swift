// Inspired by cloudinary/video_feed_ios ABR concept, rewritten with native
// Network.framework (NWPathMonitor, iOS 12.0+) + AVPlayerItem.preferredPeakBitRate.

import AVFoundation
import Foundation
import Network

struct AbrPlaybackPolicy {
    let peakBitRateBps: Double
    let forwardBufferDuration: TimeInterval
    let prefetchAheadCount: Int
}

final class NetworkAdaptiveEngine {
    static let shared = NetworkAdaptiveEngine()

    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.tiklite.network.abr", qos: .utility)
    var forceDataSaverMode = false

    private(set) var currentPolicy = AbrPlaybackPolicy(
        peakBitRateBps: 2200000,
        forwardBufferDuration: 5,
        prefetchAheadCount: 2
    )

    private init() {
        startMonitoring()
    }

    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            if self.forceDataSaverMode {
                self.currentPolicy = AbrPlaybackPolicy(
                    peakBitRateBps: 950_000,
                    forwardBufferDuration: 3.5,
                    prefetchAheadCount: 1
                )
                return
            }

            let enabled = true
            guard enabled else {
                self.currentPolicy = AbrPlaybackPolicy(
                    peakBitRateBps: 0,
                    forwardBufferDuration: 10.0,
                    prefetchAheadCount: 2
                )
                return
            }

            if path.usesInterfaceType(.wifi) && !path.isExpensive {
                self.currentPolicy = AbrPlaybackPolicy(
                    peakBitRateBps: 5_000_000,
                    forwardBufferDuration: 8.0,
                    prefetchAheadCount: 2
                )
            } else if path.isExpensive || path.usesInterfaceType(.cellular) {
                self.currentPolicy = AbrPlaybackPolicy(
                    peakBitRateBps: 2_200_000,
                    forwardBufferDuration: 5.0,
                    prefetchAheadCount: 2
                )
            } else {
                self.currentPolicy = AbrPlaybackPolicy(
                    peakBitRateBps: 950_000,
                    forwardBufferDuration: 3.5,
                    prefetchAheadCount: 1
                )
            }
        }
        monitor.start(queue: monitorQueue)
    }

    func apply(to item: AVPlayerItem) {
        let policy = currentPolicy
        item.preferredPeakBitRate = policy.peakBitRateBps
        item.preferredForwardBufferDuration = policy.forwardBufferDuration
        item.canUseNetworkResourcesForLiveStreamingWhilePaused = false
    }
}
