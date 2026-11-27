import UIKit

final class VideoGridCollectionCell: UICollectionViewCell {
    static let reuseID = "VideoGridCollectionCell"

    private let thumbView = RemoteImageView()
    private let shade = UIView()
    private let captionLabel = UILabel()
    private let badgeLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = AppTheme.surface
        contentView.layer.cornerRadius = 8
        contentView.clipsToBounds = true

        thumbView.translatesAutoresizingMaskIntoConstraints = false
        thumbView.contentMode = .scaleAspectFill
        thumbView.clipsToBounds = true
        contentView.addSubview(thumbView)

        shade.translatesAutoresizingMaskIntoConstraints = false
        shade.backgroundColor = UIColor.black.withAlphaComponent(0.28)
        contentView.addSubview(shade)

        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.textColor = .white
        captionLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        captionLabel.numberOfLines = 2
        contentView.addSubview(captionLabel)

        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgeLabel.textColor = .white
        badgeLabel.font = .systemFont(ofSize: 10, weight: .bold)
        badgeLabel.backgroundColor = UIColor.black.withAlphaComponent(0.38)
        badgeLabel.layer.cornerRadius = 5
        badgeLabel.clipsToBounds = true
        contentView.addSubview(badgeLabel)

        NSLayoutConstraint.activate([
            thumbView.topAnchor.constraint(equalTo: contentView.topAnchor),
            thumbView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            thumbView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            thumbView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            shade.topAnchor.constraint(equalTo: contentView.topAnchor),
            shade.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            shade.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            shade.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            badgeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            badgeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            captionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            captionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            captionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with item: LiteVideoItem) {
        let placeholder = item.thumbnailAssetName.flatMap { UIImage(named: $0) }
        thumbView.setImage(url: item.thumbnailURL, placeholder: placeholder ?? UIImage(named: "CoverSaigon"))
        captionLabel.text = item.caption
        badgeLabel.text = "  ▶  \(item.likeCount)  "
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        thumbView.resetForReuse()
        captionLabel.text = nil
        badgeLabel.text = nil
    }
}
