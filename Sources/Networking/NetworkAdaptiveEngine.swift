import AVFoundation
import Foundation
import Network

struct AbrPlaybackPolicy {
    let peakBitRateBps: Double
    let forwardBufferDuration: TimeInterval
    let prefetchAheadCount: Int
}

/// Adapts player bitrate and prefetch depth to the active network path.
final class NetworkAdaptiveEngine {
    static let shared = NetworkAdaptiveEngine()

    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.tiklite.network.abr", qos: .utility)
    private var latestPath: NWPath?
    private(set) var isOnUnmeteredWiFi = false

    var forceDataSaverMode = false {
        didSet {
            monitorQueue.async { [weak self] in
                guard let self = self else { return }
                self.applyPolicy(for: self.latestPath)
            }
        }
    }

    private(set) var currentPolicy = AbrPlaybackPolicy(
        peakBitRateBps: 2_200_000,
        forwardBufferDuration: 5,
        prefetchAheadCount: 2
    )

    private init() { startMonitoring() }

    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            self.latestPath = path
            self.applyPolicy(for: path)
        }
        monitor.start(queue: monitorQueue)
    }

    private func applyPolicy(for path: NWPath?) {
        isOnUnmeteredWiFi = path.map { $0.usesInterfaceType(.wifi) && !$0.isExpensive } ?? false
        if forceDataSaverMode {
            currentPolicy = AbrPlaybackPolicy(
                peakBitRateBps: 950_000,
                forwardBufferDuration: 3.5,
                prefetchAheadCount: 1
            )
            return
        }

        guard let path = path else {
            isOnUnmeteredWiFi = false
            currentPolicy = AbrPlaybackPolicy(
                peakBitRateBps: 2_200_000,
                forwardBufferDuration: 5,
                prefetchAheadCount: 2
            )
            return
        }

        if isOnUnmeteredWiFi {
            currentPolicy = AbrPlaybackPolicy(
                peakBitRateBps: 5_000_000,
                forwardBufferDuration: 8,
                prefetchAheadCount: 2
            )
        } else if path.isExpensive || path.usesInterfaceType(.cellular) {
            currentPolicy = AbrPlaybackPolicy(
                peakBitRateBps: 2_200_000,
                forwardBufferDuration: 5,
                prefetchAheadCount: 2
            )
        } else {
            currentPolicy = AbrPlaybackPolicy(
                peakBitRateBps: 950_000,
                forwardBufferDuration: 3.5,
                prefetchAheadCount: 1
            )
        }
    }

    func apply(to item: AVPlayerItem) {
        let policy = currentPolicy
        item.preferredPeakBitRate = policy.peakBitRateBps
        item.preferredForwardBufferDuration = policy.forwardBufferDuration
        item.canUseNetworkResourcesForLiveStreamingWhilePaused = false
    }
}
