// Adapted from Farhad1618/TikTok LoginView (ported to pure UIKit for iOS 12.0+)

import UIKit

final class LiteAuthViewController: UIViewController {
    var onAuthenticated: ((String) -> Void)?

    private let handleField = UITextField()
    private let passwordField = UITextField()
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.07, alpha: 1.0)
        setupForm()
    }

    private func setupForm() {
        let titleLabel = UILabel()
        titleLabel.text = "Đăng nhập TikLite"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 22)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Lưu chuỗi nhãn dán yêu thích & đồng bộ bình luận (hỗ trợ Khách)."
        subtitleLabel.font = UIFont.systemFont(ofSize: 13)
        subtitleLabel.textColor = UIColor(white: 0.65, alpha: 1)
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        handleField.placeholder = "@nickname (vd: @minh.ios12)"
        styleField(handleField)

        passwordField.placeholder = "Mật khẩu (>= 6 ký tự)"
        passwordField.isSecureTextEntry = true
        styleField(passwordField)

        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.textColor = .systemRed
        statusLabel.numberOfLines = 0
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        let loginButton = UIButton(type: .system)
        loginButton.setTitle("Đăng nhập ngay", for: .normal)
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.backgroundColor = .systemPink
        loginButton.layer.cornerRadius = 10
        loginButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        loginButton.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)

        let guestButton = UIButton(type: .system)
        guestButton.setTitle("Tiếp tục với chế độ Khách", for: .normal)
        guestButton.setTitleColor(UIColor(white: 0.8, alpha: 1), for: .normal)
        guestButton.translatesAutoresizingMaskIntoConstraints = false
        guestButton.addTarget(self, action: #selector(handleGuest), for: .touchUpInside)

        [titleLabel, subtitleLabel, handleField, passwordField, statusLabel, loginButton, guestButton]
            .forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            handleField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 28),
            handleField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            handleField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            handleField.heightAnchor.constraint(equalToConstant: 44),

            passwordField.topAnchor.constraint(equalTo: handleField.bottomAnchor, constant: 12),
            passwordField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            passwordField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            passwordField.heightAnchor.constraint(equalToConstant: 44),

            statusLabel.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 10),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            loginButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 18),
            loginButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            loginButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            loginButton.heightAnchor.constraint(equalToConstant: 46),

            guestButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 14),
            guestButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    private func styleField(_ field: UITextField) {
        field.backgroundColor = UIColor(white: 0.14, alpha: 1)
        field.textColor = .white
        field.layer.cornerRadius = 10
        field.autocapitalizationType = .none
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 12))
        field.leftViewMode = .always
        field.translatesAutoresizingMaskIntoConstraints = false
    }

    @objc private func handleLogin() {
        let rawHandle = (handleField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordField.text ?? ""
        guard !rawHandle.isEmpty, password.count >= 6 else {
            statusLabel.text = "Nhập nickname và mật khẩu tối thiểu 6 ký tự."
            return
        }
        let normalized = rawHandle.hasPrefix("@") ? rawHandle : "@\(rawHandle)"
        KeychainTokenStore.shared.currentHandle = normalized
        KeychainTokenStore.shared.saveToken("lite_session_\(UUID().uuidString)")
        onAuthenticated?(normalized)
        dismiss(animated: true)
    }

    @objc private func handleGuest() {
        KeychainTokenStore.shared.currentHandle = "@khach"
        onAuthenticated?("@khach")
        dismiss(animated: true)
    }
}
