import UIKit

final class DiscoverViewController: UIViewController, UISearchBarDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let searchBar = UISearchBar()
    private let tags = ["#xuhuong", "#saigon", "#amthuc", "#dulich", "#meo", "#lifestyle", "#handmade"]
    private var allItems: [LiteVideoItem] = LiteVideoItem.sampleFeed(page: 1)
    private var filteredItems: [LiteVideoItem] = LiteVideoItem.sampleFeed(page: 1)

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 20, right: 12)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = AppTheme.background
        cv.dataSource = self
        cv.delegate = self
        cv.register(VideoGridCollectionCell.self, forCellWithReuseIdentifier: VideoGridCollectionCell.reuseID)
        return cv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        title = "Khám phá"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Tìm", style: .plain, target: self, action: #selector(focusSearch))

        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.barStyle = .black
        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = "Tìm video, @tác giả hoặc #hashtag"
        searchBar.delegate = self
        view.addSubview(searchBar)

        let chipScroll = UIScrollView()
        chipScroll.translatesAutoresizingMaskIntoConstraints = false
        chipScroll.showsHorizontalScrollIndicator = false
        view.addSubview(chipScroll)

        let chipStack = UIStackView()
        chipStack.translatesAutoresizingMaskIntoConstraints = false
        chipStack.axis = .horizontal
        chipStack.spacing = 8
        chipScroll.addSubview(chipStack)

        for tag in tags {
            let button = UIButton(type: .system)
            button.setTitle(tag, for: .normal)
            button.setTitleColor(AppTheme.cyan, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
            button.backgroundColor = AppTheme.surface
            button.layer.cornerRadius = 12
            button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
            button.addTarget(self, action: #selector(tagTapped(_:)), for: .touchUpInside)
            chipStack.addArrangedSubview(button)
        }

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            chipScroll.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 4),
            chipScroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            chipScroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            chipScroll.heightAnchor.constraint(equalToConstant: 34),
            chipStack.topAnchor.constraint(equalTo: chipScroll.topAnchor),
            chipStack.bottomAnchor.constraint(equalTo: chipScroll.bottomAnchor),
            chipStack.leadingAnchor.constraint(equalTo: chipScroll.leadingAnchor),
            chipStack.trailingAnchor.constraint(equalTo: chipScroll.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: chipScroll.bottomAnchor, constant: 6),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func focusSearch() { searchBar.becomeFirstResponder() }

    @objc private func tagTapped(_ sender: UIButton) {
        let query = sender.title(for: .normal)?.replacingOccurrences(of: "#", with: "") ?? ""
        searchBar.text = query
        applyFilter(query)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { applyFilter(searchText) }

    private func applyFilter(_ text: String) {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if query.isEmpty { filteredItems = allItems }
        else {
            filteredItems = allItems.filter {
                $0.authorHandle.lowercased().contains(query) ||
                $0.caption.lowercased().contains(query) ||
                $0.audioTitle.lowercased().contains(query)
            }
        }
        collectionView.reloadData()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { filteredItems.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: VideoGridCollectionCell.reuseID, for: indexPath) as! VideoGridCollectionCell
        cell.configure(with: filteredItems[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = floor((collectionView.bounds.width - 32) / 2.0)
        return CGSize(width: width, height: width * 1.45)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let video = filteredItems[indexPath.item]
        let alert = UIAlertController(title: video.authorHandle, message: video.caption, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Sao chép liên kết video", style: .default) { _ in
            UIPasteboard.general.string = video.streamURL.absoluteString
        })
        alert.addAction(UIAlertAction(title: "Đóng", style: .cancel))
        if let popover = alert.popoverPresentationController {
            popover.sourceView = collectionView
            popover.sourceRect = collectionView.cellForItem(at: indexPath)?.frame ?? collectionView.bounds
        }
        present(alert, animated: true)
    }
}
