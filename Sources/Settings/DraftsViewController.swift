import AVKit
import UIKit

final class DraftsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var drafts: [LocalVideoDraft] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Bản nháp"
        view.backgroundColor = AppTheme.background
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = AppTheme.background
        tableView.separatorColor = AppTheme.separator
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 68
        tableView.tableFooterView = UIView()
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        reloadDrafts()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadDrafts()
    }

    private func reloadDrafts() {
        drafts = LocalSQLiteStore.shared.drafts()
        tableView.reloadData()
        let empty = UILabel()
        empty.text = "Chưa có bản nháp. Quay hoặc nhập video rồi chọn Xuất & Lưu bản nháp."
        empty.textColor = AppTheme.secondaryText
        empty.font = .systemFont(ofSize: 13)
        empty.textAlignment = .center
        empty.numberOfLines = 0
        empty.frame = CGRect(x: 0, y: 0, width: view.bounds.width - 48, height: 100)
        tableView.backgroundView = drafts.isEmpty ? empty : nil
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { drafts.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "DraftCell")
        let draft = drafts[indexPath.row]
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        cell.backgroundColor = AppTheme.background
        cell.textLabel?.text = draft.caption.isEmpty ? "Video chưa có mô tả" : draft.caption
        cell.textLabel?.textColor = .white
        cell.textLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        cell.textLabel?.numberOfLines = 2
        cell.detailTextLabel?.text = "♪ \(draft.soundTitle) · \(formatter.string(from: draft.createdAt))"
        cell.detailTextLabel?.textColor = AppTheme.secondaryText
        cell.detailTextLabel?.font = .systemFont(ofSize: 11)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let draft = drafts[indexPath.row]
        guard FileManager.default.fileExists(atPath: draft.filePath) else {
            showMessage("Tệp video của bản nháp không còn tồn tại trên thiết bị.")
            return
        }
        let player = AVPlayerViewController()
        player.player = AVPlayer(url: URL(fileURLWithPath: draft.filePath))
        present(player, animated: true) { player.player?.play() }
    }

    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool { true }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        let draft = drafts[indexPath.row]
        try? FileManager.default.removeItem(atPath: draft.filePath)
        LocalSQLiteStore.shared.deleteDraft(id: draft.id)
        drafts.remove(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .automatic)
    }
}
