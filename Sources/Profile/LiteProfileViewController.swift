import UIKit

private final class ProfileCollectionHeaderView: UICollectionReusableView {
    static let reuseID = "ProfileCollectionHeaderView"
    var onEdit: (() -> Void)?
    var onSegmentChanged: ((Int) -> Void)?

    private let avatarView = AvatarView()
    private let displayNameLabel = UILabel()
    private let handleLabel = UILabel()
    private let bioLabel = UILabel()
    private let postCountLabel = UILabel()
    private let followerCountLabel = UILabel()
    private let likeCountLabel = UILabel()
    private let editButton = UIButton(type: .system)
    private let shareButton = UIButton(type: .system)
    private let segments = UISegmentedControl(items: ["Video mẫu", "Đã thích", "Đã lưu"])

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = AppTheme.background

        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.contentMode = .scaleAspectFill
        avatarView.image = UIImage(named: "AvatarDefault")
        addSubview(avatarView)

        displayNameLabel.translatesAutoresizingMaskIntoConstraints = false
        displayNameLabel.textColor = .white
        displayNameLabel.font = .boldSystemFont(ofSize: 19)
        addSubview(displayNameLabel)

        handleLabel.translatesAutoresizingMaskIntoConstraints = false
        handleLabel.textColor = AppTheme.secondaryText
        handleLabel.font = .systemFont(ofSize: 13)
        addSubview(handleLabel)

        let stats = UIStackView()
        stats.translatesAutoresizingMaskIntoConstraints = false
        stats.axis = .horizontal
        stats.distribution = .fillEqually
        stats.spacing = 6
        stats.addArrangedSubview(makeStat(title: "Video mẫu", label: postCountLabel))
        stats.addArrangedSubview(makeStat(title: "Đang follow", label: followerCountLabel))
        stats.addArrangedSubview(makeStat(title: "Đã thích", label: likeCountLabel))
        addSubview(stats)

        bioLabel.translatesAutoresizingMaskIntoConstraints = false
        bioLabel.textColor = UIColor(white: 0.88, alpha: 1)
        bioLabel.font = .systemFont(ofSize: 13)
        bioLabel.numberOfLines = 2
        addSubview(bioLabel)

        editButton.translatesAutoresizingMaskIntoConstraints = false
        editButton.setTitle("Sửa hồ sơ", for: .normal)
        editButton.setTitleColor(.white, for: .normal)
        editButton.backgroundColor = AppTheme.elevated
        editButton.layer.cornerRadius = 9
        editButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        editButton.addTarget(self, action: #selector(editTapped), for: .touchUpInside)
        addSubview(editButton)

        shareButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.setTitle("Chia sẻ hồ sơ", for: .normal)
        shareButton.setTitleColor(.white, for: .normal)
        shareButton.backgroundColor = AppTheme.elevated
        shareButton.layer.cornerRadius = 9
        shareButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        shareButton.addTarget(self, action: #selector(shareTapped), for: .touchUpInside)
        addSubview(shareButton)

        segments.translatesAutoresizingMaskIntoConstraints = false
        segments.selectedSegmentIndex = 0
        segments.tintColor = AppTheme.accent
        segments.addTarget(self, action: #selector(segmentTapped), for: .valueChanged)
        addSubview(segments)

        NSLayoutConstraint.activate([
            avatarView.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            avatarView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            avatarView.widthAnchor.constraint(equalToConstant: 82),
            avatarView.heightAnchor.constraint(equalToConstant: 82),
            displayNameLabel.topAnchor.constraint(equalTo: avatarView.topAnchor, constant: 5),
            displayNameLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 17),
            displayNameLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            handleLabel.topAnchor.constraint(equalTo: displayNameLabel.bottomAnchor, constant: 5),
            handleLabel.leadingAnchor.constraint(equalTo: displayNameLabel.leadingAnchor),
            handleLabel.trailingAnchor.constraint(equalTo: displayNameLabel.trailingAnchor),
            stats.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            stats.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            stats.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 17),
            stats.heightAnchor.constraint(equalToConstant: 48),
            bioLabel.topAnchor.constraint(equalTo: stats.bottomAnchor, constant: 12),
            bioLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            bioLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            editButton.topAnchor.constraint(equalTo: bioLabel.bottomAnchor, constant: 13),
            editButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            editButton.heightAnchor.constraint(equalToConstant: 36),
            shareButton.topAnchor.constraint(equalTo: editButton.topAnchor),
            shareButton.leadingAnchor.constraint(equalTo: editButton.trailingAnchor, constant: 8),
            shareButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            shareButton.widthAnchor.constraint(equalTo: editButton.widthAnchor),
            shareButton.heightAnchor.constraint(equalTo: editButton.heightAnchor),
            segments.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            segments.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            segments.topAnchor.constraint(equalTo: editButton.bottomAnchor, constant: 14),
            segments.heightAnchor.constraint(equalToConstant: 32)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func makeStat(title: String, label: UILabel) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = AppTheme.secondaryText
        titleLabel.font = .systemFont(ofSize: 10)
        titleLabel.textAlignment = .center
        label.textColor = .white
        label.font = .boldSystemFont(ofSize: 16)
        label.textAlignment = .center
        let stack = UIStackView(arrangedSubviews: [label, titleLabel])
        stack.axis = .vertical
        stack.spacing = 2
        return stack
    }

    func configure(handle: String, displayName: String, bio: String, avatarURL: URL?, postCount: Int, likeCount: Int, selectedSegment: Int) {
        segments.selectedSegmentIndex = selectedSegment
        displayNameLabel.text = displayName
        handleLabel.text = handle
        bioLabel.text = bio.isEmpty ? "Chưa có tiểu sử. Hãy thêm vài dòng giới thiệu về bạn." : bio
        postCountLabel.text = "\(postCount)"
        followerCountLabel.text = "\(LocalSQLiteStore.shared.followingCount())"
        likeCountLabel.text = "\(likeCount)"
        if let local = UserProfileStore.shared.localAvatarURL, let image = UIImage(contentsOfFile: local.path) {
            avatarView.image = image
        } else {
            avatarView.setImage(url: avatarURL, placeholder: UIImage(named: "AvatarDefault"))
        }
    }

    @objc private func editTapped() { onEdit?() }
    @objc private func shareTapped() {
        let handle = UserProfileStore.shared.handle
        let text = "Theo dõi hồ sơ \(handle) trên TikLite"
        let activity = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.sourceView = shareButton
            popover.sourceRect = shareButton.bounds
        }
        if let controller = parentViewController { controller.present(activity, animated: true) }
    }
    @objc private func segmentTapped() { onSegmentChanged?(segments.selectedSegmentIndex) }
}

private extension UIView {
    var parentViewController: UIViewController? {
        var responder: UIResponder? = self
        while let current = responder {
            if let controller = current as? UIViewController { return controller }
            responder = current.next
        }
        return nil
    }
}

final class LiteProfileViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private var selectedSegment = 0
    private var allVideos = LiteVideoItem.sampleFeed(page: 1)
    private var visibleVideos: [LiteVideoItem] = []
    private let collectionView: UICollectionView

    init() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 2
        layout.minimumLineSpacing = 2
        layout.sectionInset = UIEdgeInsets(top: 2, left: 2, bottom: 18, right: 2)
        layout.headerReferenceSize = CGSize(width: UIScreen.main.bounds.width, height: 316)
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Hồ sơ"
        view.backgroundColor = AppTheme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: gearImage(), style: .plain, target: self, action: #selector(openSettings))
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Tài khoản", style: .plain, target: self, action: #selector(openAuth))

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = AppTheme.background
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(VideoGridCollectionCell.self, forCellWithReuseIdentifier: VideoGridCollectionCell.reuseID)
        collectionView.register(ProfileCollectionHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: ProfileCollectionHeaderView.reuseID)
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        refreshContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            let desired = CGSize(width: collectionView.bounds.width, height: 316)
            if layout.headerReferenceSize != desired {
                layout.headerReferenceSize = desired
                layout.invalidateLayout()
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshContent()
    }

    private func refreshContent() {
        allVideos = LiteVideoItem.sampleFeed(page: 1)
        switch selectedSegment {
        case 1: visibleVideos = allVideos.filter { LocalSQLiteStore.shared.isVideoLiked($0.id) }
        case 2: visibleVideos = allVideos.filter { LocalSQLiteStore.shared.isVideoBookmarked($0.id) }
        default: visibleVideos = allVideos
        }
        collectionView.reloadData()
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int { 1 }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { visibleVideos.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: VideoGridCollectionCell.reuseID, for: indexPath) as! VideoGridCollectionCell
        cell.configure(with: visibleVideos[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = floor((collectionView.bounds.width - 6) / 3)
        return CGSize(width: width, height: width * 1.35)
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: ProfileCollectionHeaderView.reuseID, for: indexPath) as! ProfileCollectionHeaderView
        let handle = UserProfileStore.shared.handle
        let likes = allVideos.filter { LocalSQLiteStore.shared.isVideoLiked($0.id) }.count
        header.configure(
            handle: handle,
            displayName: UserProfileStore.shared.displayName,
            bio: UserProfileStore.shared.bio,
            avatarURL: UserProfileStore.shared.avatarURL,
            postCount: allVideos.count,
            likeCount: likes,
            selectedSegment: selectedSegment
        )
        header.onEdit = { [weak self] in self?.editProfile() }
        header.onSegmentChanged = { [weak self] index in
            self?.selectedSegment = index
            self?.refreshContent()
        }
        return header
    }

    private func editProfile() {
        let editor = EditProfileViewController { [weak self] in self?.refreshContent() }
        navigationController?.pushViewController(editor, animated: true)
    }

    @objc private func openSettings() {
        navigationController?.pushViewController(SettingsViewController(), animated: true)
    }

    @objc private func openAuth() {
        let auth = LiteAuthViewController()
        auth.modalPresentationStyle = .fullScreen
        auth.onAuthenticated = { [weak self] _ in self?.refreshContent() }
        present(auth, animated: true)
    }

    private func gearImage() -> UIImage? {
        if #available(iOS 13.0, *) { return UIImage(systemName: "gear") }
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 22, height: 22))
        return renderer.image { context in
            UIColor.white.setStroke()
            let path = UIBezierPath(ovalIn: CGRect(x: 5, y: 5, width: 12, height: 12))
            path.lineWidth = 2
            path.stroke()
            let center = UIBezierPath(ovalIn: CGRect(x: 9, y: 9, width: 4, height: 4))
            center.lineWidth = 2
            center.stroke()
            for angle in stride(from: 0.0, to: Double.pi * 2, by: Double.pi / 4) {
                let x1 = 11 + CGFloat(cos(angle)) * 7
                let y1 = 11 + CGFloat(sin(angle)) * 7
                let x2 = 11 + CGFloat(cos(angle)) * 10
                let y2 = 11 + CGFloat(sin(angle)) * 10
                let line = UIBezierPath()
                line.move(to: CGPoint(x: x1, y: y1))
                line.addLine(to: CGPoint(x: x2, y: y2))
                line.lineWidth = 2
                line.stroke()
            }
        }
    }
}
