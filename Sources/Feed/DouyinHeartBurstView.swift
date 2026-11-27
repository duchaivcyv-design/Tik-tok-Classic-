// Adapted from sshiqiao/douyin-ios-swift (FavoriteView.swift)
// Radial 6-ray CAShapeLayer heart burst compatible with iOS 12.0+.

import QuartzCore
import UIKit

final class DouyinHeartBurstView: UIView {
    private let outlineLayer = CAShapeLayer()
    private let fillLayer = CAShapeLayer()
    private(set) var isLiked: Bool = false

    var onToggle: ((Bool) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTap))
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let path = Self.heartPath(in: bounds.insetBy(dx: 4, dy: 4))
        outlineLayer.path = path.cgPath
        fillLayer.path = path.cgPath
        outlineLayer.frame = bounds
        fillLayer.frame = bounds
    }

    private func setupLayers() {
        outlineLayer.fillColor = UIColor.white.withAlphaComponent(0.92).cgColor
        fillLayer.fillColor = UIColor(red: 0.98, green: 0.18, blue: 0.36, alpha: 1).cgColor
        fillLayer.opacity = 0
        layer.addSublayer(outlineLayer)
        layer.addSublayer(fillLayer)
    }

    func setLiked(_ liked: Bool, animated: Bool) {
        isLiked = liked
        if !animated {
            fillLayer.opacity = liked ? 1 : 0
            outlineLayer.opacity = liked ? 0 : 1
            return
        }
        startPulse(liked: liked)
    }

    @objc private func didTap() {
        let next = !isLiked
        setLiked(next, animated: true)
        onToggle?(next)
    }

    private func startPulse(liked: Bool) {
        fillLayer.opacity = liked ? 1 : 0
        outlineLayer.opacity = liked ? 0 : 1

        let pop = CAKeyframeAnimation(keyPath: "transform.scale")
        pop.values = liked ? [0.6, 1.32, 0.92, 1.0] : [1.0, 0.78, 1.0]
        pop.duration = 0.36
        layer.add(pop, forKey: "heartPop")

        guard liked else { return }
        let radius: CGFloat = min(bounds.width, bounds.height) * 0.72
        let center = CGPoint(x: bounds.midX, y: bounds.midY)

        for i in 0..<6 {
            let ray = CAShapeLayer()
            ray.position = center
            ray.fillColor = UIColor(red: 0.98, green: 0.18, blue: 0.36, alpha: 1).cgColor
            let angle = (.pi / 3.0) * CGFloat(i)
            ray.transform = CATransform3DMakeRotation(angle, 0, 0, 1)

            let startPath = UIBezierPath()
            startPath.move(to: CGPoint(x: -2, y: -radius * 0.45))
            startPath.addLine(to: CGPoint(x: 2, y: -radius * 0.45))
            startPath.addLine(to: CGPoint(x: 0, y: -radius * 0.95))
            startPath.close()

            let endPath = UIBezierPath()
            endPath.move(to: CGPoint(x: -1, y: -radius * 1.15))
            endPath.addLine(to: CGPoint(x: 1, y: -radius * 1.15))
            endPath.addLine(to: CGPoint(x: 0, y: -radius * 1.25))
            endPath.close()

            ray.path = startPath.cgPath
            layer.addSublayer(ray)

            let anim = CABasicAnimation(keyPath: "path")
            anim.fromValue = startPath.cgPath
            anim.toValue = endPath.cgPath
            anim.duration = 0.42
            anim.timingFunction = CAMediaTimingFunction(name: .easeOut)
            ray.add(anim, forKey: "rayOut")

            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = 1.0
            fade.toValue = 0.0
            fade.duration = 0.42
            ray.add(fade, forKey: "rayFade")

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                ray.removeFromSuperlayer()
            }
        }
    }

    private static func heartPath(in rect: CGRect) -> UIBezierPath {
        let w = rect.width
        let h = rect.height
        let x = rect.minX
        let y = rect.minY
        let path = UIBezierPath()
        path.move(to: CGPoint(x: x + w * 0.5, y: y + h * 0.9))
        path.addCurve(
            to: CGPoint(x: x, y: y + h * 0.3),
            controlPoint1: CGPoint(x: x + w * 0.05, y: y + h * 0.65),
            controlPoint2: CGPoint(x: x, y: y + h * 0.45)
        )
        path.addArc(
            withCenter: CGPoint(x: x + w * 0.25, y: y + h * 0.25),
            radius: w * 0.25,
            startAngle: .pi,
            endAngle: 0,
            clockwise: true
        )
        path.addArc(
            withCenter: CGPoint(x: x + w * 0.75, y: y + h * 0.25),
            radius: w * 0.25,
            startAngle: .pi,
            endAngle: 0,
            clockwise: true
        )
        path.addCurve(
            to: CGPoint(x: x + w * 0.5, y: y + h * 0.9),
            controlPoint1: CGPoint(x: x + w, y: y + h * 0.45),
            controlPoint2: CGPoint(x: x + w * 0.95, y: y + h * 0.65)
        )
        path.close()
        return path
    }
}
