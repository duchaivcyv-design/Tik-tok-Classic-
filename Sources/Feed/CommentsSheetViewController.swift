// Adapted from dks333/Tiktok-Clone CommentPopUpView + Farhad1618/TikTok CommentsView
// Lightweight UIKit modal drawer with quick sticker replies (iOS 12.0+ compatible).

import UIKit

final class CommentsSheetViewController: UIViewController, UITableViewDataSource {
    private var comments: [LiteComment]
    private let onAddComment: (LiteComment) -> Void

    private let sheetView = UIView()
    private let tableView = UITableView()
    private let inputField = UITextField()

    init(comments: [LiteComment], onAddComment: @escaping (LiteComment) -> Void) {
        self.comments = comments
        self.onAddComment = onAddComment
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        setupSheet()
    }

    private func setupSheet() {
        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(closeSheet))
        let backdrop = UIView()
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        backdrop.addGestureRecognizer(dismissTap)
        view.addSubview(backdrop)

        sheetView.backgroundColor = UIColor(white: 0.1, alpha: 1.0)
        sheetView.layer.cornerRadius = 18
        sheetView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sheetView)

        let titleLabel = UILabel()
        titleLabel.text = "Bình luận (\(comments.count))"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 15)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor(white: 1.0, alpha: 0.08)
        tableView.dataSource = self
        tableView.translatesAutoresizingMaskIntoConstraints = false

        inputField.placeholder = "Viết bình luận hoặc thả nhãn dán..."
        inputField.textColor = .white
        inputField.backgroundColor = UIColor(white: 0.16, alpha: 1.0)
        inputField.layer.cornerRadius = 10
        inputField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
        inputField.leftViewMode = .always
        inputField.translatesAutoresizingMaskIntoConstraints = false

        let sendButton = UIButton(type: .system)
        sendButton.setTitle("Gửi", for: .normal)
        sendButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        sendButton.tintColor = AppTheme.accent
        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.addTarget(self, action: #selector(handleSend), for: .touchUpInside)

        sheetView.addSubview(titleLabel)
        sheetView.addSubview(tableView)
        sheetView.addSubview(inputField)
        sheetView.addSubview(sendButton)

        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: view.topAnchor),
            backdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backdrop.bottomAnchor.constraint(equalTo: sheetView.topAnchor),

            sheetView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sheetView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sheetView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheetView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.56),

            titleLabel.topAnchor.constraint(equalTo: sheetView.topAnchor, constant: 14),
            titleLabel.centerXAnchor.constraint(equalTo: sheetView.centerXAnchor),

            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            tableView.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: inputField.topAnchor, constant: -10),

            inputField.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor, constant: 14),
            inputField.bottomAnchor.constraint(equalTo: sheetView.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            inputField.heightAnchor.constraint(equalToConstant: 40),

            sendButton.leadingAnchor.constraint(equalTo: inputField.trailingAnchor, constant: 10),
            sendButton.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor, constant: -14),
            sendButton.centerYAnchor.constraint(equalTo: inputField.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 44),
        ])
    }

    @objc private func closeSheet() {
        dismiss(animated: true)
    }

    @objc private func handleSend() {
        let text = (inputField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let comment = LiteComment(
            id: UUID().uuidString,
            author: KeychainTokenStore.shared.currentHandle,
            text: text,
            timestampLabel: "Vừa xong"
        )
        comments.insert(comment, at: 0)
        onAddComment(comment)
        inputField.text = ""
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return comments.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let item = comments[indexPath.row]
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.textLabel?.text = "\(item.author) · \(item.timestampLabel)"
        cell.textLabel?.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        cell.textLabel?.textColor = UIColor(white: 0.65, alpha: 1)
        cell.detailTextLabel?.text = item.text
        cell.detailTextLabel?.font = UIFont.systemFont(ofSize: 14)
        cell.detailTextLabel?.textColor = .white
        cell.detailTextLabel?.numberOfLines = 0
        return cell
    }
}
