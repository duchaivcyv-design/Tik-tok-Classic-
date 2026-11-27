// Adapted from SwiftLogic/TikTok-Clone (DiscoverVC.swift)
// Pure UIKit Discover & Hashtag Explorer for iOS 12.0+.

import UIKit

final class DiscoverViewController: UIViewController, UISearchBarDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let searchBar = UISearchBar()
    private let tags = ["#saigonchill", "#amthucvn", "#ios12lite", "#stickertrend", "#lofi"]
    private var allItems: [LiteVideoItem] = LiteVideoItem.sampleFeed(page: 0)
    private var filteredItems: [LiteVideoItem] = LiteVideoItem.sampleFeed(page: 0)

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 20, right: 12)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)
        cv.dataSource = self
        cv.delegate = self
        cv.register(VideoGridCollectionCell.self, forCellWithReuseIdentifier: VideoGridCollectionCell.reuseID)
        return cv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)
        title = "Khám phá"

        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.barStyle = .black
        searchBar.placeholder = "Tìm video, @tác_giả hoặc #hashtag"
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
            let btn = UIButton(type: .system)
            btn.setTitle(tag, for: .normal)
            btn.setTitleColor(UIColor(red: 0.45, green: 0.78, blue: 1.0, alpha: 1), for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
            btn.backgroundColor = UIColor(white: 0.14, alpha: 1)
            btn.layer.cornerRadius = 12
            btn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
            btn.addTarget(self, action: #selector(tagTapped(_:)), for: .touchUpInside)
            chipStack.addArrangedSubview(btn)
        }

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            chipScroll.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 6),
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
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    @objc private func tagTapped(_ sender: UIButton) {
        let query = sender.title(for: .normal)?.replacingOccurrences(of: "#", with: "") ?? ""
        searchBar.text = query
        applyFilter(query)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        applyFilter(searchText)
    }

    private func applyFilter(_ text: String) {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty {
            filteredItems = allItems
        } else {
            filteredItems = allItems.filter {
                $0.authorHandle.lowercased().contains(q) ||
                $0.caption.lowercased().contains(q) ||
                $0.audioTitle.lowercased().contains(q)
            }
        }
        collectionView.reloadData()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: VideoGridCollectionCell.reuseID, for: indexPath) as! VideoGridCollectionCell
        cell.configure(with: filteredItems[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = floor((collectionView.bounds.width - 32) / 2.0)
        return CGSize(width: width, height: width * 1.45)
    }
}
