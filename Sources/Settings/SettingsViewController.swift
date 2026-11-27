import UIKit

private struct SettingsRow {
    enum Kind { case toggle(String), action(String), info(String) }
    let title: String
    let subtitle: String?
    let kind: Kind
}

final class SettingsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView(frame: .zero, style: .grouped)
    private let sections: [(title: String, rows: [SettingsRow])] = [
        ("PHÁT VIDEO", [
            SettingsRow(title: "Tự động phát", subtitle: "Phát video khi lướt đến bài tiếp theo", kind: .toggle("autoplay")),
            SettingsRow(title: "Tiết kiệm dữ liệu", subtitle: "Giảm bitrate và số video tải trước", kind: .toggle("dataSaver")),
            SettingsRow(title: "Chất lượng video", subtitle: "Chọn mức chất lượng ưu tiên", kind: .action("quality"))
        ]),
        ("QUYỀN RIÊNG TƯ", [
            SettingsRow(title: "Tài khoản riêng tư", subtitle: "Lưu lựa chọn ở thiết bị; cần backend để áp dụng trên máy chủ", kind: .toggle("privateAccount")),
            SettingsRow(title: "Cho phép bình luận", subtitle: "Tùy chọn giao diện cho các tính năng bình luận", kind: .toggle("allowComments")),
            SettingsRow(title: "Cho phép tin nhắn", subtitle: "Tùy chọn giao diện cho hộp thư", kind: .toggle("allowMessages")),
            SettingsRow(title: "Cá nhân hóa đề xuất", subtitle: "Lựa chọn cục bộ trên thiết bị", kind: .toggle("personalization"))
        ]),
        ("TẢI XUỐNG", [
            SettingsRow(title: "Lưu video vào Ảnh", subtitle: "Ưu tiên lưu bản video đã tải về", kind: .toggle("saveToPhotos")),
            SettingsRow(title: "Chỉ tải qua Wi-Fi", subtitle: "Chặn tải trước video qua mạng di động; video đang phát vẫn cần kết nối", kind: .toggle("wifiOnlyDownloads"))
        ]),
        ("TRỢ NĂNG & ỨNG DỤNG", [
            SettingsRow(title: "Giảm chuyển động", subtitle: "Tắt các hiệu ứng trang trí không cần thiết", kind: .toggle("reducedMotion")),
            SettingsRow(title: "Thông báo", subtitle: "Lưu tùy chọn thông báo cục bộ", kind: .toggle("pushNotifications")),
            SettingsRow(title: "Ngôn ngữ", subtitle: "Giao diện hiện tại: Tiếng Việt", kind: .action("language")),
            SettingsRow(title: "Bản nháp", subtitle: "\(LocalSQLiteStore.shared.draftCount()) video đã xuất trên thiết bị", kind: .action("drafts")),
            SettingsRow(title: "Xóa bộ nhớ đệm", subtitle: "Xóa video đã cache trên thiết bị", kind: .action("cache")),
            SettingsRow(title: "Giới thiệu TikLite", subtitle: "Phiên bản và thông tin dự án", kind: .action("about")),
            SettingsRow(title: "Đăng xuất", subtitle: "Xóa thông tin đăng nhập được lưu trên thiết bị", kind: .action("logout"))
        ])
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Cài đặt và quyền riêng tư"
        view.backgroundColor = AppTheme.background
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = AppTheme.background
        tableView.separatorColor = AppTheme.separator
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 62
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    func numberOfSections(in tableView: UITableView) -> Int { sections.count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].rows.count }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { sections[section].title }

    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        guard let header = view as? UITableViewHeaderFooterView else { return }
        header.textLabel?.textColor = AppTheme.accent
        header.textLabel?.font = .systemFont(ofSize: 11, weight: .bold)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = sections[indexPath.section].rows[indexPath.row]
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "SettingsCell")
        cell.backgroundColor = AppTheme.surface
        cell.textLabel?.text = item.title
        cell.textLabel?.textColor = item.title == "Đăng xuất" ? AppTheme.accent : .white
        cell.textLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        cell.detailTextLabel?.text = item.subtitle
        cell.detailTextLabel?.textColor = AppTheme.secondaryText
        cell.detailTextLabel?.font = .systemFont(ofSize: 11)
        cell.textLabel?.numberOfLines = 1
        cell.detailTextLabel?.numberOfLines = 2
        cell.selectionStyle = .none

        switch item.kind {
        case .toggle(let key):
            let toggle = UISwitch()
            toggle.onTintColor = AppTheme.accent
            toggle.isOn = value(for: key)
            toggle.accessibilityIdentifier = key
            toggle.addTarget(self, action: #selector(toggleChanged(_:)), for: .valueChanged)
            cell.accessoryView = toggle
            cell.accessoryType = .none
        case .action:
            cell.accessoryView = nil
            cell.accessoryType = .disclosureIndicator
        case .info:
            cell.accessoryView = nil
            cell.accessoryType = .none
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = sections[indexPath.section].rows[indexPath.row]
        guard case .action(let action) = item.kind else { return }
        switch action {
        case "quality": chooseQuality()
        case "language": chooseLanguage()
        case "cache": confirmClearCache()
        case "drafts": navigationController?.pushViewController(DraftsViewController(), animated: true)
        case "about": showAbout()
        case "logout": confirmLogout()
        default: break
        }
    }

    @objc private func toggleChanged(_ sender: UISwitch) {
        guard let key = sender.accessibilityIdentifier else { return }
        let settings = AppSettings.shared
        switch key {
        case "autoplay": settings.autoplay = sender.isOn
        case "dataSaver": settings.dataSaver = sender.isOn
        case "privateAccount": settings.privateAccount = sender.isOn
        case "allowComments": settings.allowComments = sender.isOn
        case "allowMessages": settings.allowMessages = sender.isOn
        case "personalization": settings.recommendationPersonalization = sender.isOn
        case "saveToPhotos": settings.saveToPhotos = sender.isOn
        case "wifiOnlyDownloads": settings.wifiOnlyDownloads = sender.isOn
        case "reducedMotion": settings.reducedMotion = sender.isOn
        case "pushNotifications": settings.pushNotifications = sender.isOn
        default: break
        }
    }

    private func value(for key: String) -> Bool {
        let s = AppSettings.shared
        switch key {
        case "autoplay": return s.autoplay
        case "dataSaver": return s.dataSaver
        case "privateAccount": return s.privateAccount
        case "allowComments": return s.allowComments
        case "allowMessages": return s.allowMessages
        case "personalization": return s.recommendationPersonalization
        case "saveToPhotos": return s.saveToPhotos
        case "wifiOnlyDownloads": return s.wifiOnlyDownloads
        case "reducedMotion": return s.reducedMotion
        case "pushNotifications": return s.pushNotifications
        default: return false
        }
    }

    private func chooseQuality() {
        let alert = UIAlertController(title: "Chất lượng video", message: "Mức ưu tiên được lưu trên thiết bị. Bitrate thực tế còn phụ thuộc nguồn video và kết nối.", preferredStyle: .actionSheet)
        ["Tự động", "Tiết kiệm", "Cao"].forEach { option in
            alert.addAction(UIAlertAction(title: option, style: .default) { _ in
                AppSettings.shared.preferredQuality = option
                if option == "Tiết kiệm" { AppSettings.shared.dataSaver = true }
                if option == "Cao" || option == "Tự động" { AppSettings.shared.dataSaver = false }
            })
        }
        alert.addAction(UIAlertAction(title: "Hủy", style: .cancel))
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        }
        present(alert, animated: true)
    }

    private func chooseLanguage() {
        let alert = UIAlertController(title: "Ngôn ngữ", message: "Bản build hiện tại đang cung cấp giao diện tiếng Việt. Có thể bổ sung localization ở bản tiếp theo.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Đã hiểu", style: .default))
        present(alert, animated: true)
    }

    private func confirmClearCache() {
        let alert = UIAlertController(title: "Xóa bộ nhớ đệm?", message: "Video đã cache sẽ cần tải lại khi xem.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Hủy", style: .cancel))
        alert.addAction(UIAlertAction(title: "Xóa", style: .destructive) { [weak self] _ in
            VideoCacheManager.shared.clearAllCache { self?.showMessage("Đã xóa bộ nhớ đệm video.") }
        })
        present(alert, animated: true)
    }

    private func confirmLogout() {
        let alert = UIAlertController(title: "Đăng xuất?", message: "Thông tin đăng nhập trên thiết bị sẽ bị xóa. Dữ liệu hồ sơ cục bộ không bị xóa.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Hủy", style: .cancel))
        alert.addAction(UIAlertAction(title: "Đăng xuất", style: .destructive) { [weak self] _ in
            KeychainTokenStore.shared.signOut()
            self?.navigationController?.popToRootViewController(animated: true)
        })
        present(alert, animated: true)
    }

    private func showAbout() {
        showMessage("TikLite 1.1.0\nỨng dụng demo video ngắn sử dụng UIKit, AVFoundation, URLSession và SQLite. Dữ liệu feed mẫu không phải nội dung từ TikTok.", title: "Giới thiệu")
    }
}
