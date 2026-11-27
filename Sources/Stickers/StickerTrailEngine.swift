// Hardware-composited Sticker Trail Engine for iOS 12.0+
// Combines GPU CAEmitterLayer streams + pooled CALayer drag trails (zero view thrashing).

import QuartzCore
import UIKit

final class StickerTrailEngine {
    private weak var hostView: UIView?
    private let emitterLayer = CAEmitterLayer()
    private var layerPool: [CATextLayer] = []
    private let maxPooledLayers = 24
    private var poolCursor = 0
    private var lastTrailPoint: CGPoint?
    private var activeGlyphs: [String] = ["❤️", "💖", "✨", "💕"]

    init(hostView: UIView) {
        self.hostView = hostView
        setupEmitterLayer()
        prewarmPool()
    }

    func setGlyphPack(_ glyphs: [String]) {
        guard !glyphs.isEmpty else { return }
        activeGlyphs = glyphs
        rebuildEmitterCells()
    }

    func emitTapBurst(at point: CGPoint) {
        guard let host = hostView else { return }
        let count = 6
        for i in 0..<count {
            let angle = CGFloat(i) * (.pi * 2.0 / CGFloat(count)) + CGFloat.random(in: -0.25...0.25)
            let distance = CGFloat.random(in: 42...96)
            let target = CGPoint(
                x: point.x + cos(angle) * distance,
                y: point.y + sin(angle) * distance - 36
            )
            spawnPooledSticker(
                glyph: activeGlyphs[i % activeGlyphs.count],
                from: point,
                to: target,
                duration: 0.65,
                in: host.layer
            )
        }
    }

    func emitDragTrail(at point: CGPoint) {
        guard let host = hostView else { return }
        if let prev = lastTrailPoint {
            let dx = point.x - prev.x
            let dy = point.y - prev.y
            if (dx * dx + dy * dy) < 28 * 28 { return }
        }
        lastTrailPoint = point

        let glyph = activeGlyphs[poolCursor % activeGlyphs.count]
        let drift = CGPoint(
            x: point.x + CGFloat.random(in: -18...18),
            y: point.y - CGFloat.random(in: 36...72)
        )
        spawnPooledSticker(glyph: glyph, from: point, to: drift, duration: 0.85, in: host.layer)
    }

    func resetDragTrail() {
        lastTrailPoint = nil
    }

    func setAmbientStreamActive(_ active: Bool) {
        emitterLayer.birthRate = active ? 1.0 : 0.0
    }

    func layout(in bounds: CGRect) {
        emitterLayer.frame = bounds
        emitterLayer.emitterPosition = CGPoint(x: bounds.width - 42, y: bounds.height - 190)
    }

    private func setupEmitterLayer() {
        guard let host = hostView else { return }
        emitterLayer.emitterShape = .point
        emitterLayer.birthRate = 0.0
        emitterLayer.renderMode = .unordered
        rebuildEmitterCells()
        host.layer.addSublayer(emitterLayer)
    }

    private func rebuildEmitterCells() {
        guard true else {
            emitterLayer.emitterCells = []
            return
        }
        emitterLayer.emitterCells = activeGlyphs.compactMap { glyph in
            guard let cgImg = renderGlyphImage(glyph, size: 28)?.cgImage else { return nil }
            let cell = CAEmitterCell()
            cell.contents = cgImg
            cell.birthRate = 2.4
            cell.lifetime = 1.6
            cell.velocity = 88
            cell.velocityRange = 28
            cell.emissionLongitude = -.pi / 2
            cell.emissionRange = .pi / 5
            cell.scale = 0.72
            cell.scaleSpeed = 0.18
            cell.alphaSpeed = -0.62
            cell.spinRange = 0.8
            return cell
        }
    }

    private func prewarmPool() {
        for _ in 0..<maxPooledLayers {
            let layer = CATextLayer()
            layer.contentsScale = UIScreen.main.scale
            layer.alignmentMode = .center
            layer.fontSize = 30
            layer.bounds = CGRect(x: 0, y: 0, width: 40, height: 40)
            layer.opacity = 0
            layerPool.append(layer)
        }
    }

    private func spawnPooledSticker(
        glyph: String,
        from start: CGPoint,
        to end: CGPoint,
        duration: CFTimeInterval,
        in parent: CALayer
    ) {
        let layer = layerPool[poolCursor % layerPool.count]
        poolCursor += 1

        layer.removeAllAnimations()
        if layer.superlayer !== parent {
            parent.addSublayer(layer)
        }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.string = glyph
        layer.position = start
        layer.opacity = 1
        CATransaction.commit()

        let posAnim = CABasicAnimation(keyPath: "position")
        posAnim.fromValue = start
        posAnim.toValue = end

        let scaleAnim = CAKeyframeAnimation(keyPath: "transform.scale")
        scaleAnim.values = [0.4, 1.22, 0.95, 0.75]
        scaleAnim.keyTimes = [0, 0.25, 0.65, 1.0]

        let opacityAnim = CAKeyframeAnimation(keyPath: "opacity")
        opacityAnim.values = [0.0, 1.0, 1.0, 0.0]
        opacityAnim.keyTimes = [0, 0.12, 0.65, 1.0]

        let group = CAAnimationGroup()
        group.animations = [posAnim, scaleAnim, opacityAnim]
        group.duration = duration
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        group.isRemovedOnCompletion = true
        layer.add(group, forKey: "stickerTrailBurst")
    }

    private func renderGlyphImage(_ glyph: String, size: CGFloat) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            (glyph as NSString).draw(
                in: CGRect(x: 0, y: 0, width: size, height: size),
                withAttributes: [.font: UIFont.systemFont(ofSize: size * 0.8)]
            )
        }
    }
}
