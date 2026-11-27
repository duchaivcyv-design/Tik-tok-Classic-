import UIKit

final class EditProfileViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private let nameField = UITextField()
    private let handleField = UITextField()
    private let bioView = UITextView()
    private let avatarView = AvatarView()
    private let onSaved: () -> Void

    init(onSaved: @escaping () -> Void) {
        self.onSaved = onSaved
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Sửa hồ sơ"
        view.backgroundColor = AppTheme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Lưu", style: .done, target: self, action: #selector(saveProfile))
        buildUI()
    }

    private func buildUI() {
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.contentMode = .scaleAspectFill
        avatarView.image = UIImage(named: "AvatarDefault")
        if let local = UserProfileStore.shared.localAvatarURL { avatarView.image = UIImage(contentsOfFile: local.path) }
        avatarView.isUserInteractionEnabled = true
        avatarView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(changeAvatar)))
        view.addSubview(avatarView)

        let photoHint = UILabel()
        photoHint.translatesAutoresizingMaskIntoConstraints = false
        photoHint.text = "Chạm ảnh để thay đổi"
        photoHint.textColor = AppTheme.secondaryText
        photoHint.font = .systemFont(ofSize: 11)
        photoHint.textAlignment = .center
        view.addSubview(photoHint)

        style(nameField, placeholder: "Tên hiển thị")
        nameField.text = UserProfileStore.shared.displayName
        style(handleField, placeholder: "Tên người dùng")
        handleField.text = UserProfileStore.shared.handle

        bioView.translatesAutoresizingMaskIntoConstraints = false
        bioView.text = UserProfileStore.shared.bio
        bioView.textColor = .white
        bioView.font = .systemFont(ofSize: 14)
        bioView.backgroundColor = AppTheme.surface
        bioView.layer.cornerRadius = 10
        bioView.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        view.addSubview(bioView)

        let fields = [nameField, handleField]
        fields.forEach(view.addSubview)
        NSLayoutConstraint.activate([
            avatarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 22),
            avatarView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 88),
            avatarView.heightAnchor.constraint(equalToConstant: 88),
            photoHint.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 7),
            photoHint.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nameField.topAnchor.constraint(equalTo: photoHint.bottomAnchor, constant: 24),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            nameField.heightAnchor.constraint(equalToConstant: 48),
            handleField.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 12),
            handleField.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            handleField.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            handleField.heightAnchor.constraint(equalTo: nameField.heightAnchor),
            bioView.topAnchor.constraint(equalTo: handleField.bottomAnchor, constant: 12),
            bioView.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            bioView.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            bioView.heightAnchor.constraint(equalToConstant: 112)
        ])
    }

    private func style(_ field: UITextField, placeholder: String) {
        field.translatesAutoresizingMaskIntoConstraints = false
        field.placeholder = placeholder
        field.textColor = .white
        field.tintColor = AppTheme.accent
        field.backgroundColor = AppTheme.surface
        field.layer.cornerRadius = 10
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 13, height: 10))
        field.leftViewMode = .always
        field.autocapitalizationType = .none
    }

    @objc private func changeAvatar() {
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        present(picker, animated: true)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage else { return }
        do {
            try UserProfileStore.shared.saveAvatar(image)
            avatarView.image = image
        } catch {
            showMessage(error.localizedDescription)
        }
    }

    @objc private func saveProfile() {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let rawHandle = (handleField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedHandle = rawHandle.hasPrefix("@") ? rawHandle : "@\(rawHandle)"
        let username = normalizedHandle.replacingOccurrences(of: "@", with: "")
        guard !name.isEmpty, username.range(of: "^[A-Za-z0-9._]{2,24}$", options: .regularExpression) != nil else {
            showMessage("Tên hiển thị không được để trống. Tên người dùng phải có 2–24 ký tự gồm chữ, số, dấu chấm hoặc gạch dưới.")
            return
        }
        UserProfileStore.shared.displayName = name
        UserProfileStore.shared.handle = normalizedHandle
        UserProfileStore.shared.bio = bioView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        // This is the local display handle; a backend profile API can sync it later.
        KeychainTokenStore.shared.currentHandle = normalizedHandle
        onSaved()
        navigationController?.popViewController(animated: true)
    }
}
