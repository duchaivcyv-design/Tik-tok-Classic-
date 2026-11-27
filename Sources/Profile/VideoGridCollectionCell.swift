// Adapted from sshiqiao/douyin-ios-swift (AwemeCollectionCell.swift)
// Async AVAssetImageGenerator thumbnail cell for Discover & Profile grids on iOS 12.0+.

import AVFoundation
import UIKit

final class VideoGridCollectionCell: UICollectionViewCell {
    static let reuseID = "VideoGridCollectionCell"

    private let thumbView = UIImageView()
    private let captionLabel = UILabel()
    private let badgeLabel = UILabel()
    private var currentVideoID: String?

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = UIColor(red: 0.10, green: 0.12, blue: 0.16, alpha: 1)
        contentView.layer.cornerRadius = 10
        contentView.clipsToBounds = true

        thumbView.translatesAutoresizingMaskIntoConstraints = false
        thumbView.contentMode = .scaleAspectFill
        contentView.addSubview(thumbView)

        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.textColor = .white
        captionLabel.font = .systemFont(ofSize: 11, weight: .medium)
        captionLabel.numberOfLines = 2
        contentView.addSubview(captionLabel)

        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgeLabel.textColor = UIColor(white: 0.9, alpha: 1)
        badgeLabel.font = .monospacedDigitSystemFont(ofSize: 10, weight: .semibold)
        contentView.addSubview(badgeLabel)

        NSLayoutConstraint.activate([
            thumbView.topAnchor.constraint(equalTo: contentView.topAnchor),
            thumbView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            thumbView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            thumbView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            badgeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            badgeLabel.bottomAnchor.constraint(equalTo: captionLabel.topAnchor, constant: -4),

            captionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            captionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            captionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with item: LiteVideoItem) {
        currentVideoID = item.id
        captionLabel.text = item.caption
        badgeLabel.text = "▶ \(item.likeCount)"
        thumbView.image = nil

        if let cached = VideoCacheManager.shared.cachedFileURL(for: item.streamURL) {
            let asset = AVURLAsset(url: cached)
            let gen = AVAssetImageGenerator(asset: asset)
            gen.appliesPreferredTrackTransform = true
            gen.maximumSize = CGSize(width: 240, height: 360)
            DispatchQueue.global(qos: .utility).async {
                var actualTime = CMTime.zero
                if let cg = try? gen.copyCGImage(at: CMTime(seconds: 0.5, preferredTimescale: 600), actualTime: &actualTime) {
                    let img = UIImage(cgImage: cg)
                    DispatchQueue.main.async {
                        if self.currentVideoID == item.id {
                            self.thumbView.image = img
                        }
                    }
                }
            }
        }
    }
}
