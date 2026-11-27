import UIKit

final class InboxViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private struct InboxItem {
        let handle: String
        let detail: String
        let time: String
    }

    private let activityItems = [
        InboxItem(handle: "@minhanh", detail: "đã thả tim một video bạn xem", time: "2p"),
        InboxItem(handle: "@tuan.ios", detail: "đã bình luận trong cộng đồng", time: "14p"),
        InboxItem(handle: "@foodie.vn", detail: "đã bắt đầu theo dõi bạn", time: "1g"),
        InboxItem(handle: "@tech.ios12", detail: "đã nhắc đến bạn trong một video", time: "3g")
    ]
    private let contacts = ["@minhanh", "@tuan.ios", "@foodie.vn", "@tech.ios12"]
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let segmented = UISegmentedControl(items: ["Hoạt động", "Tin nhắn"])
    private var showingMessages = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Hộp thư"
        view.backgroundColor = AppTheme.background
        navigationItem.largeTitleDisplayMode = .never

        segmented.translatesAutoresizingMaskIntoConstraints = false
        segmented.selectedSegmentIndex = 0
        segmented.tintColor = AppTheme.accent
        segmented.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        view.addSubview(segmented)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = AppTheme.background
        tableView.separatorColor = AppTheme.separator
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 72
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            segmented.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            segmented.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmented.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            segmented.heightAnchor.constraint(equalToConstant: 34),
            tableView.topAnchor.constraint(equalTo: segmented.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    @objc private func segmentChanged() {
        showingMessages = segmented.selectedSegmentIndex == 1
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if showingMessages { return AppSettings.shared.allowMessages ? contacts.count : 0 }
        return activityItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "InboxCell")
        cell.backgroundColor = AppTheme.background
        cell.textLabel?.textColor = .white
        cell.textLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        cell.detailTextLabel?.textColor = AppTheme.secondaryText
        cell.detailTextLabel?.font = .systemFont(ofSize: 12)
        cell.imageView?.image = UIImage(named: "AvatarDefault")
        cell.imageView?.layer.cornerRadius = 22
        cell.imageView?.clipsToBounds = true

        if showingMessages {
            let peer = contacts[indexPath.row]
            let last = LocalMessageStore.shared.lastMessage(for: peer)
            cell.textLabel?.text = peer
            cell.detailTextLabel?.text = last?.text ?? "Bắt đầu cuộc trò chuyện"
            cell.accessoryType = .disclosureIndicator
        } else {
            let item = activityItems[indexPath.row]
            cell.textLabel?.text = item.handle
            cell.detailTextLabel?.text = "\(item.detail) · \(item.time)"
            cell.accessoryType = .none
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard showingMessages else { return }
        guard AppSettings.shared.allowMessages else {
            showMessage("Tin nhắn đang bị tắt trong Cài đặt và quyền riêng tư.")
            return
        }
        let chat = DirectChatViewController(peerHandle: contacts[indexPath.row])
        present(UINavigationController(rootViewController: chat), animated: true)
    }
}
