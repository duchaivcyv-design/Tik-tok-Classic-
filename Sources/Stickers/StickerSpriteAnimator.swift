// Zero-dependency keyframe sprite sticker & vinyl disc GPU rotator (iOS 12.0+)

import QuartzCore
import UIKit

final class StickerSpriteAnimator {
    /// Drives smooth frame-by-frame animated stickers on a CALayer without Lottie/SDWebImage
    static func playSpriteFrames(_ frames: [CGImage], on layer: CALayer, fps: Double = 24) {
        guard !frames.isEmpty else { return }
        let anim = CAKeyframeAnimation(keyPath: "contents")
        anim.values = frames
        anim.duration = Double(frames.count) / max(fps, 1)
        anim.repeatCount = .infinity
        anim.calculationMode = .discrete
        layer.add(anim, forKey: "tikliteSpriteLoop")
    }

    /// GPU-composited rotating vinyl audio disc for VideoFeedCell
    static func attachAudioSpin(to layer: CALayer) {
        if layer.animation(forKey: "tikliteAudioSpin") != nil { return }
        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        spin.fromValue = 0
        spin.toValue = Double.pi * 2
        spin.duration = 4.2
        spin.repeatCount = .infinity
        spin.isRemovedOnCompletion = false
        layer.add(spin, forKey: "tikliteAudioSpin")
    }
}
