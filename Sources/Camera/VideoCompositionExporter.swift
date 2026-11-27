// Adapted from SwiftLogic/TikTok-Clone (VideoMerger.swift)
// Pure AVMutableComposition + AVAssetExportSession multi-segment video & speed composer for iOS 12.0+.

import AVFoundation
import Foundation

enum VideoCompositionExporter {
    static func mergeSegments(
        _ urls: [URL],
        speedRate: Float = 1.0,
        completion: @escaping (URL?) -> Void
    ) {
        let composition = AVMutableComposition()
        guard let videoTrack = composition.addMutableTrack(
            withMediaType: .video,
            preferredTrackID: kCMPersistentTrackID_Invalid
        ) else {
            completion(nil)
            return
        }
        let audioTrack = composition.addMutableTrack(
            withMediaType: .audio,
            preferredTrackID: kCMPersistentTrackID_Invalid
        )

        var cursor = CMTime.zero
        for url in urls {
            let asset = AVURLAsset(url: url)
            guard let srcVideo = asset.tracks(withMediaType: .video).first else { continue }
            let duration = asset.duration
            let range = CMTimeRange(start: .zero, duration: duration)

            try? videoTrack.insertTimeRange(range, of: srcVideo, at: cursor)
            videoTrack.preferredTransform = srcVideo.preferredTransform

            if let srcAudio = asset.tracks(withMediaType: .audio).first {
                try? audioTrack?.insertTimeRange(range, of: srcAudio, at: cursor)
            }
            cursor = CMTimeAdd(cursor, duration)
        }

        if speedRate != 1.0 && speedRate > 0 {
            let scaled = CMTimeMultiplyByFloat64(cursor, multiplier: Float64(1.0 / speedRate))
            composition.scaleTimeRange(CMTimeRange(start: .zero, duration: cursor), toDuration: scaled)
        }

        let outURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("tiklite_export_\(UUID().uuidString).mp4")
        guard let exporter = AVAssetExportSession(
            asset: composition,
            presetName: AVAssetExportPreset1280x720
        ) else {
            completion(nil)
            return
        }
        exporter.outputURL = outURL
        exporter.outputFileType = .mp4
        exporter.shouldOptimizeForNetworkUse = true
        exporter.exportAsynchronously {
            completion(exporter.status == .completed ? outURL : nil)
        }
    }
}
