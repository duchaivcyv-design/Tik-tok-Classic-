import UIKit

final class PhoneAuthViewController: UIViewController {
    var onAuthenticated: ((String) -> Void)?

    private let phoneField = UITextField()
    private let codeField = UITextField()
    private let statusLabel = UILabel()
    private let actionButton = UIButton(type: .system)
    private var requestedPhone: String?
    private var isVerifying = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Số điện thoại"
        view.backgroundColor = AppTheme.background
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Đóng", style: .plain, target: self, action: #selector(close))
        buildUI()
    }

    private func buildUI() {
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Đăng nhập bằng số điện thoại"
        titleLabel.font = .boldSystemFont(ofSize: 23)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0

        let subtitle = UILabel()
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        subtitle.text = "Nhập số theo định dạng quốc tế, ví dụ +84901234567. Mã xác minh được gửi bởi máy chủ OTP của ứng dụng."
        subtitle.font = .systemFont(ofSize: 13)
        subtitle.textColor = AppTheme.secondaryText
        subtitle.numberOfLines = 0

        style(phoneField, placeholder: "+84 901 234 567", keyboard: .phonePad)
        style(codeField, placeholder: "Mã xác minh 6 số", keyboard: .numberPad)
        codeField.isHidden = true

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.textColor = AppTheme.secondaryText
        statusLabel.numberOfLines = 0

        actionButton.translatesAutoresizingMaskIntoConstraints = false
        actionButton.setTitle("Gửi mã xác minh", for: .normal)
        actionButton.setTitleColor(.white, for: .normal)
        actionButton.backgroundColor = AppTheme.accent
        actionButton.layer.cornerRadius = 12
        actionButton.titleLabel?.font = .boldSystemFont(ofSize: 15)
        actionButton.addTarget(self, action: #selector(handleAction), for: .touchUpInside)

        [titleLabel, subtitle, phoneField, codeField, statusLabel, actionButton].forEach(view.addSubview)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 22),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -22),
            subtitle.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            subtitle.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitle.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            phoneField.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 26),
            phoneField.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            phoneField.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            phoneField.heightAnchor.constraint(equalToConstant: 50),
            codeField.topAnchor.constraint(equalTo: phoneField.bottomAnchor, constant: 12),
            codeField.leadingAnchor.constraint(equalTo: phoneField.leadingAnchor),
            codeField.trailingAnchor.constraint(equalTo: phoneField.trailingAnchor),
            codeField.heightAnchor.constraint(equalToConstant: 50),
            statusLabel.topAnchor.constraint(equalTo: codeField.bottomAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: phoneField.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: phoneField.trailingAnchor),
            actionButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 20),
            actionButton.leadingAnchor.constraint(equalTo: phoneField.leadingAnchor),
            actionButton.trailingAnchor.constraint(equalTo: phoneField.trailingAnchor),
            actionButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func style(_ field: UITextField, placeholder: String, keyboard: UIKeyboardType) {
        field.translatesAutoresizingMaskIntoConstraints = false
        field.placeholder = placeholder
        field.keyboardType = keyboard
        field.textColor = .white
        field.tintColor = AppTheme.accent
        field.backgroundColor = AppTheme.surface
        field.layer.cornerRadius = 10
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 10))
        field.leftViewMode = .always
    }

    @objc private func handleAction() {
        if isVerifying { verifyCode() } else { sendCode() }
    }

    private func sendCode() {
        let phone = (phoneField.text ?? "").replacingOccurrences(of: " ", with: "")
        guard phone.range(of: "^\\+[1-9][0-9]{7,14}$", options: .regularExpression) != nil else {
            statusLabel.textColor = AppTheme.accent
            statusLabel.text = "Số điện thoại chưa đúng định dạng E.164."
            return
        }
        setLoading(true, title: "Đang gửi mã…")
        AuthAPIClient.shared.sendPhoneCode(phone: phone) { [weak self] result in
            guard let self = self else { return }
            self.setLoading(false, title: "Gửi mã xác minh")
            switch result {
            case .success:
                self.requestedPhone = phone
                self.isVerifying = true
                self.codeField.isHidden = false
                self.actionButton.setTitle("Xác minh và đăng nhập", for: .normal)
                self.statusLabel.textColor = AppTheme.cyan
                self.statusLabel.text = "Máy chủ đã tiếp nhận yêu cầu. Nhập mã được gửi đến điện thoại."
            case .failure(let error):
                self.statusLabel.textColor = AppTheme.accent
                self.statusLabel.text = error.localizedDescription
            }
        }
    }

    private func verifyCode() {
        let code = (codeField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard code.count >= 4, let phone = requestedPhone else {
            statusLabel.text = "Nhập mã xác minh hợp lệ."
            return
        }
        setLoading(true, title: "Đang xác minh…")
        AuthAPIClient.shared.verifyPhoneCode(phone: phone, code: code) { [weak self] result in
            guard let self = self else { return }
            self.setLoading(false, title: "Xác minh và đăng nhập")
            switch result {
            case .success(let account):
                KeychainTokenStore.shared.signIn(handle: account.handle, token: account.sessionToken, provider: "phone", subject: phone)
                let callback = self.onAuthenticated
                self.dismiss(animated: true) { callback?(account.handle) }
            case .failure(let error):
                self.statusLabel.textColor = AppTheme.accent
                self.statusLabel.text = error.localizedDescription
            }
        }
    }

    private func setLoading(_ loading: Bool, title: String) {
        actionButton.isEnabled = !loading
        actionButton.setTitle(title, for: .normal)
        actionButton.alpha = loading ? 0.65 : 1
    }

    @objc private func close() { dismiss(animated: true) }
}
