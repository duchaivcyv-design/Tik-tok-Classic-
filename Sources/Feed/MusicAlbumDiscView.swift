// Adapted from sshiqiao/douyin-ios-swift (MusicAlbumView.swift)
// GPU spinning vinyl record + 3 staggered Bezier-curved floating music notes for iOS 12.0+.

import QuartzCore
import UIKit

final class MusicAlbumDiscView: UIView {
    private let discContainer = UIView()
    private let innerBadge = UILabel()
    private var noteLayers: [CATextLayer] = []
    private var isAnimating = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupDisc()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        discContainer.frame = bounds
        discContainer.layer.cornerRadius = bounds.width / 2.0
        innerBadge.frame = CGRect(
            x: bounds.width * 0.28,
            y: bounds.height * 0.28,
            width: bounds.width * 0.44,
            height: bounds.height * 0.44
        )
        innerBadge.layer.cornerRadius = innerBadge.bounds.width / 2.0
    }

    private func setupDisc() {
        discContainer.backgroundColor = UIColor(white: 0.12, alpha: 0.95)
        discContainer.layer.borderWidth = 2.0
        discContainer.layer.borderColor = UIColor(white: 0.32, alpha: 0.85).cgColor
        addSubview(discContainer)

        innerBadge.backgroundColor = UIColor(red: 0.95, green: 0.24, blue: 0.45, alpha: 1)
        innerBadge.text = "♪"
        innerBadge.textColor = .white
        innerBadge.textAlignment = .center
        innerBadge.font = .boldSystemFont(ofSize: 12)
        innerBadge.clipsToBounds = true
        discContainer.addSubview(innerBadge)
    }

    func startAnimating() {
        guard !isAnimating else { return }
        isAnimating = true

        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        spin.fromValue = 0
        spin.toValue = CGFloat.pi * 2.0
        spin.duration = 4.2
        spin.repeatCount = .infinity
        spin.isRemovedOnCompletion = false
        discContainer.layer.add(spin, forKey: "vinylSpin")

        spawnNote(glyph: "♪", delay: 0.0)
        spawnNote(glyph: "♫", delay: 1.1)
        spawnNote(glyph: "♪", delay: 2.2)
    }

    func stopAnimating() {
        isAnimating = false
        discContainer.layer.removeAllAnimations()
        noteLayers.forEach { $0.removeFromSuperlayer() }
        noteLayers.removeAll()
    }

    private func spawnNote(glyph: String, delay: CFTimeInterval) {
        let note = CATextLayer()
        note.string = glyph
        note.fontSize = 13
        note.foregroundColor = UIColor.white.withAlphaComponent(0.9).cgColor
        note.contentsScale = UIScreen.main.scale
        note.alignmentMode = .center
        note.frame = CGRect(x: 0, y: 0, width: 16, height: 16)
        note.opacity = 0
        layer.addSublayer(note)
        noteLayers.append(note)

        let begin = CGPoint(x: bounds.midX, y: bounds.midY)
        let end = CGPoint(x: begin.x - 34, y: begin.y - 68)
        let control = CGPoint(x: begin.x - 48, y: begin.y - 18)

        let bezier = UIBezierPath()
        bezier.move(to: begin)
        bezier.addQuadCurve(to: end, controlPoint: control)

        let pathAnim = CAKeyframeAnimation(keyPath: "position")
        pathAnim.path = bezier.cgPath

        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0.0, 0.95, 0.75, 0.0]
        fade.keyTimes = [0.0, 0.2, 0.7, 1.0]

        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = [0.5, 1.05, 0.9]

        let group = CAAnimationGroup()
        group.animations = [pathAnim, fade, scale]
        group.duration = 2.8
        group.beginTime = CACurrentMediaTime() + delay
        group.repeatCount = .infinity
        group.isRemovedOnCompletion = false
        note.add(group, forKey: "floatingNote")
    }
}
