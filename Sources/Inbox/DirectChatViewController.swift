// Adapted from sshiqiao/douyin-ios-swift (ChatListController + EmotionSelector)
// Pure UIKit 1-1 chat with quick sticker replies for iOS 12.0+.

import UIKit

final class DirectChatViewController: UIViewController, UITableViewDataSource {
    private let peerHandle: String
    private var messages: [(author: String, text: String)]
    private let tableView = UITableView()
    private let inputField = UITextField()

    init(peerHandle: String) {
        self.peerHandle = peerHandle
        self.messages = [
            (peerHandle, "Chào bạn! Bản TikLite chạy iOS 12 mượt không?"),
        ]
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = peerHandle
        view.backgroundColor = UIColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 1)
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Đóng",
            style: .done,
            target: self,
            action: #selector(closeChat)
        )

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        view.addSubview(tableView)

        inputField.translatesAutoresizingMaskIntoConstraints = false
        inputField.placeholder = "Nhắn tin..."
        inputField.textColor = .white
        inputField.backgroundColor = UIColor(white: 0.14, alpha: 1)
        inputField.layer.cornerRadius = 10
        inputField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 38))
        inputField.leftViewMode = .always
        view.addSubview(inputField)

        let sendBtn = UIButton(type: .system)
        sendBtn.translatesAutoresizingMaskIntoConstraints = false
        sendBtn.setTitle("Gửi", for: .normal)
        sendBtn.setTitleColor(.white, for: .normal)
        sendBtn.backgroundColor = UIColor(red: 0.15, green: 0.56, blue: 0.96, alpha: 1)
        sendBtn.layer.cornerRadius = 10
        sendBtn.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)
        view.addSubview(sendBtn)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: inputField.topAnchor, constant: -10),

            inputField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            inputField.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            inputField.heightAnchor.constraint(equalToConstant: 40),

            sendBtn.leadingAnchor.constraint(equalTo: inputField.trailingAnchor, constant: 8),
            sendBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            sendBtn.centerYAnchor.constraint(equalTo: inputField.centerYAnchor),
            sendBtn.widthAnchor.constraint(equalToConstant: 64),
            sendBtn.heightAnchor.constraint(equalToConstant: 40),
        ])
    }

    @objc private func sendMessage() {
        let txt = inputField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !txt.isEmpty else { return }
        messages.append((KeychainTokenStore.shared.currentHandle, txt))
        inputField.text = nil
        tableView.reloadData()
    }

    @objc private func closeChat() {
        dismiss(animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "MsgCell")
        let msg = messages[indexPath.row]
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.textLabel?.text = msg.author
        cell.textLabel?.textColor = UIColor(white: 0.6, alpha: 1)
        cell.textLabel?.font = .systemFont(ofSize: 11, weight: .semibold)
        cell.detailTextLabel?.text = msg.text
        cell.detailTextLabel?.textColor = .white
        cell.detailTextLabel?.font = .systemFont(ofSize: 14)
        return cell
    }
}
