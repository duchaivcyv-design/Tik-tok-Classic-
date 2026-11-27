import AuthenticationServices
import UIKit

final class LiteAuthViewController: UIViewController {
    var onAuthenticated: ((String) -> Void)?

    private var googleService: GoogleSignInService?
    @available(iOS 13.0, *) private var appleCoordinator: AppleSignInCoordinator?
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        modalPresentationStyle = .fullScreen
        buildUI()
    }

    private func buildUI() {
        let closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setTitle("Để sau", for: .normal)
        closeButton.setTitleColor(AppTheme.secondaryText, for: .normal)
        closeButton.addTarget(self, action: #selector(continueAsGuest), for: .touchUpInside)

        let logo = UILabel()
        logo.translatesAutoresizingMaskIntoConstraints = false
        logo.text = "tıkLite"
        logo.font = .systemFont(ofSize: 42, weight: .heavy)
        logo.textColor = .white
        logo.textAlignment = .center

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Một thế giới video\nngắn đang chờ bạn"
        titleLabel.font = .boldSystemFont(ofSize: 27)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2

        let subtitle = UILabel()
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        subtitle.text = "Đăng nhập để đồng bộ hồ sơ và các hoạt động của bạn."
        subtitle.font = .systemFont(ofSize: 14)
        subtitle.textColor = AppTheme.secondaryText
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 0

        let phoneButton = makeButton(title: "☎  Tiếp tục với số điện thoại", fill: AppTheme.accent, titleColor: .white)
        phoneButton.addTarget(self, action: #selector(openPhone), for: .touchUpInside)

        let googleButton = makeButton(title: "G  Tiếp tục với Google", fill: .white, titleColor: UIColor(white: 0.12, alpha: 1))
        googleButton.addTarget(self, action: #selector(startGoogle), for: .touchUpInside)

        let appleButton: UIControl
        if #available(iOS 13.0, *) {
            let button = ASAuthorizationAppleIDButton(type: .signIn, style: .white)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.addTarget(self, action: #selector(startApple), for: .touchUpInside)
            appleButton = button
        } else {
            let button = makeButton(title: "  Đăng nhập Apple (yêu cầu iOS 13+)", fill: AppTheme.surface, titleColor: AppTheme.secondaryText)
            button.isEnabled = false
            appleButton = button
        }

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.textColor = AppTheme.secondaryText
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center

        let terms = UILabel()
        terms.translatesAutoresizingMaskIntoConstraints = false
        terms.text = "Bản demo: Apple và Google có thể lưu danh tính cục bộ; đồng bộ đa thiết bị cần backend. Đăng nhập số điện thoại luôn cần API OTP."
        terms.font = .systemFont(ofSize: 10)
        terms.textColor = UIColor(white: 0.48, alpha: 1)
        terms.textAlignment = .center
        terms.numberOfLines = 0

        [closeButton, logo, titleLabel, subtitle, phoneButton, googleButton, appleButton, statusLabel, terms].forEach(view.addSubview)
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logo.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logo.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -190),
            titleLabel.topAnchor.constraint(equalTo: logo.bottomAnchor, constant: 22),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            subtitle.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            subtitle.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitle.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            phoneButton.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 38),
            phoneButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            phoneButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            phoneButton.heightAnchor.constraint(equalToConstant: 50),
            googleButton.topAnchor.constraint(equalTo: phoneButton.bottomAnchor, constant: 12),
            googleButton.leadingAnchor.constraint(equalTo: phoneButton.leadingAnchor),
            googleButton.trailingAnchor.constraint(equalTo: phoneButton.trailingAnchor),
            googleButton.heightAnchor.constraint(equalTo: phoneButton.heightAnchor),
            appleButton.topAnchor.constraint(equalTo: googleButton.bottomAnchor, constant: 12),
            appleButton.leadingAnchor.constraint(equalTo: phoneButton.leadingAnchor),
            appleButton.trailingAnchor.constraint(equalTo: phoneButton.trailingAnchor),
            appleButton.heightAnchor.constraint(equalTo: phoneButton.heightAnchor),
            statusLabel.topAnchor.constraint(equalTo: appleButton.bottomAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: phoneButton.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: phoneButton.trailingAnchor),
            terms.leadingAnchor.constraint(equalTo: phoneButton.leadingAnchor),
            terms.trailingAnchor.constraint(equalTo: phoneButton.trailingAnchor),
            terms.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18)
        ])
    }

    private func makeButton(title: String, fill: UIColor, titleColor: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.backgroundColor = fill
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .boldSystemFont(ofSize: 15)
        return button
    }

    @objc private func openPhone() {
        let phone = PhoneAuthViewController()
        phone.onAuthenticated = { [weak self] handle in self?.complete(handle: handle) }
        let navigation = UINavigationController(rootViewController: phone)
        navigation.modalPresentationStyle = .fullScreen
        present(navigation, animated: true)
    }

    @objc private func startGoogle() {
        statusLabel.textColor = AppTheme.secondaryText
        statusLabel.text = "Đang kết nối Google…"
        let service = GoogleSignInService()
        googleService = service
        service.completion = { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let account):
                let localHandle = "@" + (account.email.components(separatedBy: "@").first ?? "user").lowercased()
                UserProfileStore.shared.displayName = account.displayName
                if AuthConfiguration.phoneAPIBaseURL != nil {
                    AuthAPIClient.shared.exchangeProviderToken(provider: "google", identityToken: account.idToken, subject: account.subject) { [weak self] serverResult in
                        guard let self = self else { return }
                        switch serverResult {
                        case .success(let session):
                            KeychainTokenStore.shared.signIn(handle: session.handle, token: session.sessionToken, provider: "google", subject: account.subject)
                            self.complete(handle: session.handle)
                        case .failure(let error):
                            self.statusLabel.textColor = AppTheme.accent
                            self.statusLabel.text = "Google đã xác thực, nhưng máy chủ TikLite không tạo được phiên: \(error.localizedDescription)"
                        }
                    }
                } else {
                    KeychainTokenStore.shared.signIn(handle: localHandle, token: account.idToken, provider: "google", subject: account.subject)
                    self.statusLabel.textColor = AppTheme.cyan
                    self.statusLabel.text = "Google đã xác thực. Tài khoản hiện lưu cục bộ; cần backend để đồng bộ đa thiết bị."
                    self.complete(handle: localHandle)
                }
            case .failure(let error):
                self.statusLabel.textColor = AppTheme.accent
                self.statusLabel.text = error.localizedDescription
            }
            self.googleService = nil
        }
        service.start()
    }

    @objc private func startApple() {
        guard #available(iOS 13.0, *) else { return }
        let coordinator = AppleSignInCoordinator()
        appleCoordinator = coordinator
        coordinator.completion = { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let credential):
                let localHandle = credential.handle
                if !credential.displayName.isEmpty { UserProfileStore.shared.displayName = credential.displayName }
                if AuthConfiguration.phoneAPIBaseURL != nil {
                    AuthAPIClient.shared.exchangeProviderToken(provider: "apple", identityToken: credential.identityToken, subject: credential.subject, nonce: credential.nonce) { [weak self] serverResult in
                        guard let self = self else { return }
                        switch serverResult {
                        case .success(let session):
                            KeychainTokenStore.shared.signIn(handle: session.handle, token: session.sessionToken, provider: "apple", subject: credential.subject)
                            self.complete(handle: session.handle)
                        case .failure(let error):
                            self.statusLabel.textColor = AppTheme.accent
                            self.statusLabel.text = "Apple đã xác thực, nhưng máy chủ TikLite không tạo được phiên: \(error.localizedDescription)"
                        }
                    }
                } else {
                    KeychainTokenStore.shared.signIn(handle: localHandle, token: credential.identityToken, provider: "apple", subject: credential.subject)
                    self.statusLabel.textColor = AppTheme.cyan
                    self.statusLabel.text = "Apple đã xác thực. Tài khoản hiện lưu cục bộ; cần backend để xác minh token và đồng bộ đa thiết bị."
                    self.complete(handle: localHandle)
                }
            case .failure(let error):
                self.statusLabel.textColor = AppTheme.accent
                self.statusLabel.text = error.localizedDescription
            }
            self.appleCoordinator = nil
        }
        coordinator.start(from: self)
    }

    @objc private func continueAsGuest() {
        KeychainTokenStore.shared.signOut()
        KeychainTokenStore.shared.currentHandle = "@khach"
        complete(handle: "@khach")
    }

    private func complete(handle: String) {
        UserProfileStore.shared.handle = handle
        onAuthenticated?(handle)
        dismiss(animated: true)
    }

    deinit { googleService?.cancel() }
}
