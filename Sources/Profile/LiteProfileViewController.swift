// Lightweight Cache, Auth & Data Saver dashboard inspired by dks333/Tiktok-Clone ProfileViewModel

import UIKit

final class LiteProfileViewController: UIViewController {
    private let accountLabel = UILabel()
    private let cacheLabel = UILabel()
    private let dataSaverSwitch = UISwitch()
    private let authButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.06, alpha: 1.0)
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshStats()
    }

    private func setupUI() {
        let titleLabel = UILabel()
        titleLabel.text = "TikLite · Tối ưu iOS 12.0+"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        accountLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        accountLabel.textColor = UIColor(red: 0.45, green: 0.78, blue: 1.0, alpha: 1.0)
        accountLabel.translatesAutoresizingMaskIntoConstraints = false

        authButton.setTitle("Đổi tài khoản / Đăng nhập", for: .normal)
        authButton.setTitleColor(.white, for: .normal)
        authButton.backgroundColor = UIColor(white: 0.16, alpha: 1.0)
        authButton.layer.cornerRadius = 10
        authButton.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        authButton.translatesAutoresizingMaskIntoConstraints = false
        authButton.addTarget(self, action: #selector(openAuth), for: .touchUpInside)

        cacheLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .medium)
        cacheLabel.textColor = UIColor(white: 0.85, alpha: 1)
        cacheLabel.numberOfLines = 0
        cacheLabel.translatesAutoresizingMaskIntoConstraints = false

        let saverTitle = UILabel()
        saverTitle.text = "Chế độ Siêu tiết kiệm 3G/4G (950 Kbps)"
        saverTitle.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        saverTitle.textColor = .white
        saverTitle.translatesAutoresizingMaskIntoConstraints = false

        dataSaverSwitch.isOn = NetworkAdaptiveEngine.shared.forceDataSaverMode
        dataSaverSwitch.translatesAutoresizingMaskIntoConstraints = false
        dataSaverSwitch.addTarget(self, action: #selector(toggleDataSaver), for: .valueChanged)

        let clearButton = UIButton(type: .system)
        clearButton.setTitle("Xóa bộ nhớ đệm video", for: .normal)
        clearButton.setTitleColor(.white, for: .normal)
        clearButton.backgroundColor = .systemPink
        clearButton.layer.cornerRadius = 10
        clearButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.addTarget(self, action: #selector(handleClearCache), for: .touchUpInside)

        [titleLabel, accountLabel, authButton, cacheLabel, saverTitle, dataSaverSwitch, clearButton]
            .forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            accountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            accountLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            authButton.topAnchor.constraint(equalTo: accountLabel.bottomAnchor, constant: 12),
            authButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            authButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            authButton.heightAnchor.constraint(equalToConstant: 40),

            cacheLabel.topAnchor.constraint(equalTo: authButton.bottomAnchor, constant: 24),
            cacheLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cacheLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            saverTitle.topAnchor.constraint(equalTo: cacheLabel.bottomAnchor, constant: 24),
            saverTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            dataSaverSwitch.centerYAnchor.constraint(equalTo: saverTitle.centerYAnchor),
            dataSaverSwitch.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            clearButton.topAnchor.constraint(equalTo: saverTitle.bottomAnchor, constant: 28),
            clearButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            clearButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            clearButton.heightAnchor.constraint(equalToConstant: 44),
        ])
    }

    private func refreshStats() {
        accountLabel.text = "Tài khoản hiện tại: \(KeychainTokenStore.shared.currentHandle)"
        let mb = VideoCacheManager.shared.currentDiskUsageMB()
        cacheLabel.text = String(format: "Dung lượng video đã cache: %.1f MB / 150 MB", mb)
    }

    @objc private func openAuth() {
        let authVC = LiteAuthViewController()
        authVC.onAuthenticated = { [weak self] _ in
            self?.refreshStats()
        }
        present(authVC, animated: true)
    }

    @objc private func toggleDataSaver() {
        NetworkAdaptiveEngine.shared.forceDataSaverMode = dataSaverSwitch.isOn
    }

    @objc private func handleClearCache() {
        VideoCacheManager.shared.clearAllCache { [weak self] in
            self?.refreshStats()
        }
    }
}
