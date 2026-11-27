import UIKit

final class DirectChatViewController: UIViewController, UITableViewDataSource, UITextFieldDelegate {
    private let peerHandle: String
    private var messages: [LocalChatMessage] = []
    private let tableView = UITableView()
    private let inputField = UITextField()
    private let sendButton = UIButton(type: .system)
    private var inputBottomConstraint: NSLayoutConstraint?

    init(peerHandle: String) {
        self.peerHandle = peerHandle
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = peerHandle
        view.backgroundColor = AppTheme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Đóng", style: .done, target: self, action: #selector(closeChat))
        messages = LocalMessageStore.shared.messages(for: peerHandle)
        buildUI()
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChange(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        showEmptyStateIfNeeded()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    private func buildUI() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.keyboardDismissMode = .interactive
        view.addSubview(tableView)

        inputField.translatesAutoresizingMaskIntoConstraints = false
        inputField.placeholder = AppSettings.shared.allowMessages ? "Nhắn tin…" : "Tin nhắn đang tắt"
        inputField.isEnabled = AppSettings.shared.allowMessages
        inputField.delegate = self
        inputField.textColor = .white
        inputField.tintColor = AppTheme.accent
        inputField.backgroundColor = AppTheme.surface
        inputField.layer.cornerRadius = 10
        inputField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 38))
        inputField.leftViewMode = .always
        view.addSubview(inputField)

        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.setTitle("Gửi", for: .normal)
        sendButton.setTitleColor(.white, for: .normal)
        sendButton.backgroundColor = AppTheme.accent
        sendButton.layer.cornerRadius = 10
        sendButton.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)
        sendButton.isEnabled = AppSettings.shared.allowMessages
        view.addSubview(sendButton)

        inputBottomConstraint = inputField.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: inputField.topAnchor, constant: -10),
            inputField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            inputField.heightAnchor.constraint(equalToConstant: 42),
            inputField.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -8),
            inputBottomConstraint!,
            sendButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            sendButton.centerYAnchor.constraint(equalTo: inputField.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 62),
            sendButton.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    @objc private func sendMessage() {
        let text = inputField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty, AppSettings.shared.allowMessages else { return }
        let message = LocalChatMessage(id: UUID().uuidString, author: KeychainTokenStore.shared.currentHandle, text: text, timestamp: Date())
        messages.append(message)
        LocalMessageStore.shared.append(message, for: peerHandle)
        inputField.text = nil
        tableView.reloadData()
        scrollToLatest()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendMessage()
        return true
    }

    @objc private func closeChat() { dismiss(animated: true) }

    @objc private func keyboardWillChange(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardHeight = max(0, view.bounds.maxY - frame.minY - view.safeAreaInsets.bottom)
        inputBottomConstraint?.constant = -(keyboardHeight + 8)
        UIView.animate(withDuration: 0.25) { self.view.layoutIfNeeded() }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        inputBottomConstraint?.constant = -12
        UIView.animate(withDuration: 0.25) { self.view.layoutIfNeeded() }
    }

    private func showEmptyStateIfNeeded() {
        guard messages.isEmpty else { return }
        let label = UILabel()
        label.text = "Chưa có tin nhắn. Hãy gửi lời chào đầu tiên."
        label.textColor = AppTheme.secondaryText
        label.font = .systemFont(ofSize: 13)
        label.textAlignment = .center
        label.numberOfLines = 0
        tableView.backgroundView = label
    }

    private func scrollToLatest() {
        guard !messages.isEmpty else { return }
        tableView.scrollToRow(at: IndexPath(row: messages.count - 1, section: 0), at: .bottom, animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { messages.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "MessageCell")
        let message = messages[indexPath.row]
        let ownMessage = message.author == KeychainTokenStore.shared.currentHandle
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.textLabel?.text = "\(message.author) · \(DateFormatter.localizedString(from: message.timestamp, dateStyle: .none, timeStyle: .short))"
        cell.textLabel?.textColor = ownMessage ? AppTheme.cyan : AppTheme.secondaryText
        cell.textLabel?.font = .systemFont(ofSize: 11, weight: .semibold)
        cell.detailTextLabel?.text = message.text
        cell.detailTextLabel?.textColor = .white
        cell.detailTextLabel?.font = .systemFont(ofSize: 14)
        cell.detailTextLabel?.numberOfLines = 0
        return cell
    }
}
