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
    private var videos: [LiteVideoItem] = []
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
                self.videos = newItems
                self.collectionView.reloadData()
                self.playVisibleCell(at: 0)
            } else {
                let start = self.videos.count
                self.videos.append(contentsOf: newItems)
                let indexPaths = (start..<self.videos.count).map { IndexPath(item: $0, section: 0) }
                self.collectionView.insertItems(at: indexPaths)
            }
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
            cell.play()
        }
    }
}
