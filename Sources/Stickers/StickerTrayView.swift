// Lightweight horizontal sticker pack switcher for iOS 12.0+ (Pure UIKit)

import UIKit

struct StickerPackModel {
    let title: String
    let glyphs: [String]
}

final class StickerTrayView: UIView {
    static let packs: [StickerPackModel] = [
        StickerPackModel(title: "Tim", glyphs: ["❤️", "💖", "✨", "💕"]),
        StickerPackModel(title: "Lửa", glyphs: ["🔥", "⚡", "💥", "🚀"]),
        StickerPackModel(title: "Sao", glyphs: ["⭐", "🌟", "💫", "✨"]),
        StickerPackModel(title: "Lễ hội", glyphs: ["🎉", "🥳", "💎", "🎵"]),
    ]

    var onSelectPack: (([String]) -> Void)?
    private let stack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.black.withAlphaComponent(0.72)
        layer.cornerRadius = 16

        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
        ])

        for (index, pack) in Self.packs.enumerated() {
            let btn = UIButton(type: .system)
            btn.tag = index
            btn.setTitle("\(pack.glyphs[0]) \(pack.title)", for: .normal)
            btn.setTitleColor(.white, for: .normal)
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
            btn.backgroundColor = UIColor(white: 1.0, alpha: 0.12)
            btn.layer.cornerRadius = 10
            btn.addTarget(self, action: #selector(handlePackTap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func handlePackTap(_ sender: UIButton) {
        let pack = Self.packs[sender.tag]
        onSelectPack?(pack.glyphs)
    }
}
