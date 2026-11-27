// Adapted from SwiftLogic/TikTok-Clone (NotificationsVC) & sshiqiao/douyin-ios-swift (ChatListController)
// Notifications & Direct Inbox view controller for iOS 12.0+.

import UIKit

final class InboxViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let items: [(sender: String, detail: String, time: String)] = [
        ("@minhanh", "đã thả tim video hoàng hôn của bạn ❤️", "2p"),
        ("@tuan.ios", "đã bình luận: iPhone 7 iOS 12 chạy mượt 🔥", "14p"),
        ("@foodie.vn", "đã bắt đầu theo dõi bạn", "1g"),
        ("@tech.ios12", "Nhấn để mở tin nhắn trực tiếp", "3g"),
    ]
    private let tableView = UITableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Hộp thư"
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor(white: 0.16, alpha: 1)
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "InboxCell")
        let row = items[indexPath.row]
        cell.backgroundColor = .clear
        cell.textLabel?.text = row.sender
        cell.textLabel?.textColor = .white
        cell.textLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        cell.detailTextLabel?.text = "\(row.detail) · \(row.time)"
        cell.detailTextLabel?.textColor = UIColor(white: 0.72, alpha: 1)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let chat = DirectChatViewController(peerHandle: items[indexPath.row].sender)
        present(UINavigationController(rootViewController: chat), animated: true)
    }
}
