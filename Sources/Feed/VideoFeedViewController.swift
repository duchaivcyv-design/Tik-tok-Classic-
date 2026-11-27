// Adapted from cloudinary/video_feed_ios VideoFeedViewController + VideoFeedCollectionHandler
// Supports iOS 12.0+ with vertical paging, prefetching, infinite pagination & pull-to-refresh.

import UIKit

final class VideoFeedViewController: UIViewController,
    UICollectionViewDataSource,
    UICollectionViewDelegate,
    UICollectionViewDelegateFlowLayout,
    UICollectionViewDataSourcePrefetching,
    VideoFeedCellDelegate
{
    private var allVideos: [LiteVideoItem] = []
    private var videos: [LiteVideoItem] = []
    private var showingFollowing = false
    private let topBar = UIView()
    private let followingButton = UIButton(type: .system)
    private let forYouButton = UIButton(type: .system)
    private let topSearchButton = UIButton(type: .system)
    private var currentPage = 1
    private var isFetchingPage = false
    private var collectionView: UICollectionView!
    private let refreshControl = UIRefreshControl()
    private var currentActiveRow = 0

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupCollectionView()
        setupTopBar()
        loadFeed(reset: true)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        playVisibleCell(at: currentActiveRow)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        VideoPlayerPool.shared.pauseAll()
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0

        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: layout)
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.backgroundColor = .black
        collectionView.isPagingEnabled = true
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.prefetchDataSource = self
        collectionView.register(VideoFeedCell.self, forCellWithReuseIdentifier: VideoFeedCell.reuseId)

        refreshControl.tintColor = .white
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        collectionView.refreshControl = refreshControl

        view.addSubview(collectionView)
    }

    private func setupTopBar() {
        topBar.translatesAutoresizingMaskIntoConstraints = false
        topBar.backgroundColor = UIColor.black.withAlphaComponent(0.16)
        view.addSubview(topBar)

        followingButton.translatesAutoresizingMaskIntoConstraints = false
        followingButton.setTitle("Đang Follow", for: .normal)
        followingButton.setTitleColor(UIColor.white.withAlphaComponent(0.70), for: .normal)
        followingButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        followingButton.addTarget(self, action: #selector(showFollowingFeed), for: .touchUpInside)
        topBar.addSubview(followingButton)

        forYouButton.translatesAutoresizingMaskIntoConstraints = false
        forYouButton.setTitle("Dành cho bạn", for: .normal)
        forYouButton.setTitleColor(.white, for: .normal)
        forYouButton.titleLabel?.font = .boldSystemFont(ofSize: 15)
        forYouButton.addTarget(self, action: #selector(showForYouFeed), for: .touchUpInside)
        topBar.addSubview(forYouButton)

        topSearchButton.translatesAutoresizingMaskIntoConstraints = false
        topSearchButton.setTitle("⌕", for: .normal)
        topSearchButton.setTitleColor(.white, for: .normal)
        topSearchButton.titleLabel?.font = .systemFont(ofSize: 28, weight: .medium)
        topSearchButton.addTarget(self, action: #selector(openDiscover), for: .touchUpInside)
        topBar.addSubview(topSearchButton)

        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 46),
            followingButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            followingButton.trailingAnchor.constraint(equalTo: forYouButton.leadingAnchor, constant: -14),
            forYouButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            forYouButton.centerXAnchor.constraint(equalTo: topBar.centerXAnchor),
            topSearchButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            topSearchButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -16),
            topSearchButton.widthAnchor.constraint(equalToConstant: 30)
        ])
    }

    private func applyFeedMode() {
        if showingFollowing {
            videos = allVideos.filter { LocalSQLiteStore.shared.isFollowing($0.authorHandle) }
        } else {
            videos = allVideos
        }
        let emptyLabel = UILabel()
        emptyLabel.text = "Chưa có nhà sáng tạo nào trong danh sách follow. Nhấn + Follow ở video để thêm."
        emptyLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        emptyLabel.font = .systemFont(ofSize: 13, weight: .medium)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.frame = CGRect(x: 24, y: 0, width: max(view.bounds.width - 48, 1), height: 90)
        collectionView.backgroundView = showingFollowing && videos.isEmpty ? emptyLabel : nil
        followingButton.setTitleColor(showingFollowing ? .white : UIColor.white.withAlphaComponent(0.70), for: .normal)
        followingButton.titleLabel?.font = showingFollowing ? .boldSystemFont(ofSize: 15) : .systemFont(ofSize: 14, weight: .semibold)
        forYouButton.setTitleColor(showingFollowing ? UIColor.white.withAlphaComponent(0.70) : .white, for: .normal)
        forYouButton.titleLabel?.font = showingFollowing ? .systemFont(ofSize: 14, weight: .semibold) : .boldSystemFont(ofSize: 15)
        collectionView.reloadData()
        collectionView.layoutIfNeeded()
    }

    @objc private func showFollowingFeed() {
        showingFollowing = true
        currentActiveRow = 0
        applyFeedMode()
        collectionView.setContentOffset(.zero, animated: false)
        collectionView.layoutIfNeeded()
        playVisibleCell(at: 0)
    }

    @objc private func showForYouFeed() {
        showingFollowing = false
        currentActiveRow = 0
        applyFeedMode()
        collectionView.setContentOffset(.zero, animated: false)
        collectionView.layoutIfNeeded()
        playVisibleCell(at: 0)
    }

    @objc private func openDiscover() {
        tabBarController?.selectedIndex = 1
    }

    @objc private func handleRefresh() {
        loadFeed(reset: true)
    }

    private func loadFeed(reset: Bool) {
        guard !isFetchingPage else { return }
        isFetchingPage = true
        let nextPage = reset ? 1 : currentPage + 1

        FeedAPIService.shared.fetchFeed(page: nextPage) { [weak self] newItems in
            guard let self = self else { return }
            self.isFetchingPage = false
            self.refreshControl.endRefreshing()
            self.currentPage = nextPage

            if reset {
                self.allVideos = newItems
                self.currentActiveRow = 0
            } else {
                self.allVideos.append(contentsOf: newItems)
            }
            self.applyFeedMode()
            self.playVisibleCell(at: self.currentActiveRow)
        }
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return videos.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: VideoFeedCell.reuseId,
            for: indexPath
        ) as! VideoFeedCell
        cell.delegate = self
        cell.configure(with: videos[indexPath.item])
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        return collectionView.bounds.size
    }

    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        if AppSettings.shared.wifiOnlyDownloads && !NetworkAdaptiveEngine.shared.isOnUnmeteredWiFi { return }
        let maxAhead = NetworkAdaptiveEngine.shared.currentPolicy.prefetchAheadCount
        for indexPath in indexPaths.prefix(maxAhead) where indexPath.item < videos.count {
            VideoPlayerPool.shared.preload(video: videos[indexPath.item])
        }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        activateCurrentPage()
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { activateCurrentPage() }
    }

    func videoFeedCellDidTapComments(_ cell: VideoFeedCell, video: LiteVideoItem) {
        guard let idx = videos.firstIndex(where: { $0.id == video.id }) else { return }
        let sheet = CommentsSheetViewController(comments: videos[idx].comments) { [weak self] comment in
            self?.videos[idx].comments.insert(comment, at: 0)
            self?.videos[idx].commentCount += 1
            self?.collectionView.reloadItems(at: [IndexPath(item: idx, section: 0)])
        }
        present(sheet, animated: true)
    }

    func videoFeedCellDidTapShare(_ cell: VideoFeedCell, video: LiteVideoItem) {
        let sheet = ShareSheetViewController(video: video)
        present(sheet, animated: true)
    }

    private func activateCurrentPage() {
        guard !videos.isEmpty else { return }
        let pageHeight = max(collectionView.bounds.height, 1)
        let row = max(0, min(videos.count - 1, Int(round(collectionView.contentOffset.y / pageHeight))))
        currentActiveRow = row
        playVisibleCell(at: row)

        if row >= videos.count - 2 {
            loadFeed(reset: false)
        }
    }

    private func playVisibleCell(at row: Int) {
        guard row < videos.count else { return }
        VideoPlayerPool.shared.pauseAll(except: videos[row].id)
        if let cell = collectionView.cellForItem(at: IndexPath(item: row, section: 0)) as? VideoFeedCell {
            if AppSettings.shared.autoplay { cell.play() } else { cell.pause() }
        }
    }
}
