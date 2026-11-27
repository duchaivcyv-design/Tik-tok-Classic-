// Merged from cloudinary/video_feed_ios VideoCell + VideoShort minimal UX
// Pure UIKit + CoreAnimation (iOS 12.0+ compatible, zero SwiftUI or SnapKit).

import AVFoundation
import UIKit

protocol VideoFeedCellDelegate: AnyObject {
    func videoFeedCellDidTapComments(_ cell: VideoFeedCell, video: LiteVideoItem)
    func videoFeedCellDidTapShare(_ cell: VideoFeedCell, video: LiteVideoItem)
}

final class VideoFeedCell: UICollectionViewCell {
    static let reuseId = "VideoFeedCell"
    weak var delegate: VideoFeedCellDelegate?

    private let playerLayer = AVPlayerLayer()
    private let bottomGradient = CAGradientLayer()
    private let authorLabel = UILabel()
    private let captionLabel = UILabel()
    private let audioLabel = UILabel()
    private let audioDiscView = UIView()
    private let likeButton = UIButton(type: .system)
    private let commentButton = UIButton(type: .system)
    private let shareButton = UIButton(type: .system)
    private let stickerToggleButton = UIButton(type: .system)
    private let stickerTray = StickerTrayView()

    private var stickerEngine: StickerTrailEngine?
    private var currentVideo: LiteVideoItem?
    private var currentEntry: ManagedPlayerEntry?
    private var isPausedManually = false
    private var isAmbientStickerOn = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupHierarchy()
        setupGestures()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = contentView.bounds
        bottomGradient.frame = CGRect(
            x: 0,
            y: contentView.bounds.height * 0.55,
            width: contentView.bounds.width,
            height: contentView.bounds.height * 0.45
        )
        stickerEngine?.layout(in: contentView.bounds)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentEntry?.queuePlayer.pause()
        playerLayer.player = nil
        currentEntry = nil
        isPausedManually = false
        stickerTray.isHidden = true
    }

    func configure(with video: LiteVideoItem) {
        currentVideo = video
        authorLabel.text = video.authorHandle
        captionLabel.text = video.caption
        audioLabel.text = "♪ \(video.audioTitle)"
        updateLikeButton(isLiked: video.isLiked, count: video.likeCount)
        commentButton.setTitle("💬 \(video.commentCount)", for: .normal)

        let entry = VideoPlayerPool.shared.playerEntry(for: video)
        currentEntry = entry
        playerLayer.player = entry.queuePlayer
    }

    func play() {
        guard !isPausedManually else { return }
        currentEntry?.queuePlayer.play()
        StickerSpriteAnimator.attachAudioSpin(to: audioDiscView.layer)
    }

    func pause() {
        currentEntry?.queuePlayer.pause()
        audioDiscView.layer.removeAnimation(forKey: "tikliteAudioSpin")
    }

    private func setupHierarchy() {
        backgroundColor = .black
        playerLayer.videoGravity = .resizeAspectFill
        contentView.layer.addSublayer(playerLayer)

        bottomGradient.colors = [UIColor.clear.cgColor, UIColor.black.withAlphaComponent(0.75).cgColor]
        contentView.layer.addSublayer(bottomGradient)

        stickerEngine = StickerTrailEngine(hostView: contentView)

        authorLabel.font = UIFont.boldSystemFont(ofSize: 16)
        authorLabel.textColor = .white
        authorLabel.translatesAutoresizingMaskIntoConstraints = false

        captionLabel.font = UIFont.systemFont(ofSize: 14)
        captionLabel.textColor = UIColor(white: 0.92, alpha: 1)
        captionLabel.numberOfLines = 2
        captionLabel.translatesAutoresizingMaskIntoConstraints = false

        audioLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        audioLabel.textColor = UIColor(white: 0.8, alpha: 1)
        audioLabel.translatesAutoresizingMaskIntoConstraints = false

        audioDiscView.backgroundColor = UIColor(white: 0.14, alpha: 1.0)
        audioDiscView.layer.cornerRadius = 18
        audioDiscView.layer.borderWidth = 2
        audioDiscView.layer.borderColor = UIColor.systemPink.cgColor
        audioDiscView.translatesAutoresizingMaskIntoConstraints = false

        [likeButton, commentButton, shareButton].forEach { btn in
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
            btn.tintColor = .white
            btn.setTitleColor(.white, for: .normal)
            btn.translatesAutoresizingMaskIntoConstraints = false
        }
        likeButton.addTarget(self, action: #selector(handleLikeTapped), for: .touchUpInside)
        commentButton.addTarget(self, action: #selector(handleCommentTapped), for: .touchUpInside)
        shareButton.setTitle("↗ Chia sẻ", for: .normal)
        shareButton.addTarget(self, action: #selector(handleShareTapped), for: .touchUpInside)

        stickerToggleButton.setTitle("✨ Nhãn dán", for: .normal)
        stickerToggleButton.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        stickerToggleButton.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        stickerToggleButton.setTitleColor(.white, for: .normal)
        stickerToggleButton.layer.cornerRadius = 14
        stickerToggleButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        stickerToggleButton.translatesAutoresizingMaskIntoConstraints = false
        stickerToggleButton.addTarget(self, action: #selector(handleToggleStickerStream), for: .touchUpInside)

        stickerTray.isHidden = true
        stickerTray.translatesAutoresizingMaskIntoConstraints = false
        stickerTray.onSelectPack = { [weak self] glyphs in
            self?.stickerEngine?.setGlyphPack(glyphs)
            self?.stickerEngine?.emitTapBurst(at: CGPoint(x: self?.contentView.bounds.midX ?? 160, y: self?.contentView.bounds.midY ?? 300))
        }

        [authorLabel, captionLabel, audioLabel, audioDiscView, likeButton, commentButton, shareButton, stickerToggleButton, stickerTray]
            .forEach { contentView.addSubview($0) }

        NSLayoutConstraint.activate([
            authorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            authorLabel.trailingAnchor.constraint(lessThanOrEqualTo: likeButton.leadingAnchor, constant: -16),
            authorLabel.bottomAnchor.constraint(equalTo: captionLabel.topAnchor, constant: -6),

            captionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            captionLabel.trailingAnchor.constraint(lessThanOrEqualTo: likeButton.leadingAnchor, constant: -16),
            captionLabel.bottomAnchor.constraint(equalTo: audioLabel.topAnchor, constant: -6),

            audioLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            audioLabel.trailingAnchor.constraint(lessThanOrEqualTo: audioDiscView.leadingAnchor, constant: -16),
            audioLabel.bottomAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.bottomAnchor, constant: -18),

            audioDiscView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            audioDiscView.bottomAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.bottomAnchor, constant: -14),
            audioDiscView.widthAnchor.constraint(equalToConstant: 36),
            audioDiscView.heightAnchor.constraint(equalToConstant: 36),

            likeButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            likeButton.bottomAnchor.constraint(equalTo: commentButton.topAnchor, constant: -14),

            commentButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            commentButton.bottomAnchor.constraint(equalTo: shareButton.topAnchor, constant: -14),

            shareButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            shareButton.bottomAnchor.constraint(equalTo: stickerToggleButton.topAnchor, constant: -14),

            stickerToggleButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stickerToggleButton.bottomAnchor.constraint(equalTo: audioDiscView.topAnchor, constant: -16),

            stickerTray.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stickerTray.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stickerTray.bottomAnchor.constraint(equalTo: authorLabel.topAnchor, constant: -12),
            stickerTray.heightAnchor.constraint(equalToConstant: 44),
        ])
    }

    private func setupGestures() {
        let singleTap = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap))
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        singleTap.require(toFail: doubleTap)

        let panTrail = UIPanGestureRecognizer(target: self, action: #selector(handleStickerPan(_:)))
        panTrail.cancelsTouchesInView = false

        contentView.addGestureRecognizer(singleTap)
        contentView.addGestureRecognizer(doubleTap)
        contentView.addGestureRecognizer(panTrail)
    }

    @objc private func handleSingleTap() {
        isPausedManually.toggle()
        isPausedManually ? pause() : play()
    }

    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: contentView)
        stickerEngine?.emitTapBurst(at: point)
        let burst = DouyinHeartBurstView(frame: CGRect(x: point.x - 28, y: point.y - 28, width: 56, height: 56))
        burst.isUserInteractionEnabled = false
        contentView.addSubview(burst)
        burst.setLiked(true, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            burst.removeFromSuperview()
        }
        if var video = currentVideo, !video.isLiked {
            video.isLiked = true
            video.likeCount += 1
            currentVideo = video
            LocalSQLiteStore.shared.setLiked(true, for: video.id)
            updateLikeButton(isLiked: true, count: video.likeCount)
        }
    }

    @objc private func handleStickerPan(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .changed:
            stickerEngine?.emitDragTrail(at: gesture.location(in: contentView))
        case .ended, .cancelled:
            stickerEngine?.resetDragTrail()
        default:
            break
        }
    }

    @objc private func handleLikeTapped() {
        guard var video = currentVideo else { return }
        video.isLiked.toggle()
        video.likeCount += video.isLiked ? 1 : -1
        currentVideo = video
        LocalSQLiteStore.shared.setLiked(video.isLiked, for: video.id)
        updateLikeButton(isLiked: video.isLiked, count: video.likeCount)
    }

    @objc private func handleCommentTapped() {
        guard let video = currentVideo else { return }
        delegate?.videoFeedCellDidTapComments(self, video: video)
    }

    @objc private func handleShareTapped() {
        guard let video = currentVideo else { return }
        delegate?.videoFeedCellDidTapShare(self, video: video)
    }

    @objc private func handleToggleStickerStream() {
        isAmbientStickerOn.toggle()
        stickerTray.isHidden = !isAmbientStickerOn
        stickerEngine?.setAmbientStreamActive(isAmbientStickerOn)
        stickerToggleButton.backgroundColor = isAmbientStickerOn
            ? UIColor.systemPink.withAlphaComponent(0.75)
            : UIColor.black.withAlphaComponent(0.45)
    }

    private func updateLikeButton(isLiked: Bool, count: Int) {
        let heart = isLiked ? "♥" : "♡"
        likeButton.setTitle("\(heart) \(count)", for: .normal)
        likeButton.setTitleColor(isLiked ? .systemPink : .white, for: .normal)
    }
}
