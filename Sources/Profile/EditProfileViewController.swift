// Adapted from SwiftLogic/TikTok-Clone (EditProfileVC.swift)
// Pure UIKit Profile Editor backed by KeychainTokenStore for iOS 12.0+.

import UIKit

final class EditProfileViewController: UIViewController {
    private let handleField = UITextField()
    private let onSaved: () -> Void

    init(onSaved: @escaping () -> Void) {
        self.onSaved = onSaved
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Sửa hồ sơ"
        view.backgroundColor = UIColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 1)

        handleField.translatesAutoresizingMaskIntoConstraints = false
        handleField.text = KeychainTokenStore.shared.currentHandle
        handleField.textColor = .white
        handleField.backgroundColor = UIColor(white: 0.14, alpha: 1)
        handleField.layer.cornerRadius = 10
        handleField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 42))
        handleField.leftViewMode = .always
        view.addSubview(handleField)

        let saveBtn = UIButton(type: .system)
        saveBtn.translatesAutoresizingMaskIntoConstraints = false
        saveBtn.setTitle("Lưu thay đổi", for: .normal)
        saveBtn.setTitleColor(.white, for: .normal)
        saveBtn.backgroundColor = UIColor(red: 0.15, green: 0.56, blue: 0.96, alpha: 1)
        saveBtn.layer.cornerRadius = 10
        saveBtn.addTarget(self, action: #selector(saveProfile), for: .touchUpInside)
        view.addSubview(saveBtn)

        NSLayoutConstraint.activate([
            handleField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            handleField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            handleField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            handleField.heightAnchor.constraint(equalToConstant: 44),

            saveBtn.topAnchor.constraint(equalTo: handleField.bottomAnchor, constant: 16),
            saveBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            saveBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            saveBtn.heightAnchor.constraint(equalToConstant: 44),
        ])
    }

    @objc private func saveProfile() {
        let updated = handleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "@ban"
        if !updated.isEmpty {
            KeychainTokenStore.shared.signIn(handle: updated, token: "profile_updated")
        }
        onSaved()
        dismiss(animated: true)
    }
}
