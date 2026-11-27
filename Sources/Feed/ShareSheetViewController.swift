// Adapted from sshiqiao/douyin-ios-swift (SharePopView.swift)
// Lightweight Share, Save-to-Photos & Report sheet for iOS 12.0+.

import Photos
import UIKit

final class ShareSheetViewController: UIViewController {
    private let video: LiteVideoItem
    private let sheetView = UIView()
    private let statusLabel = UILabel()

    init(video: LiteVideoItem) {
        self.video = video
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.45)

        let tapBg = UITapGestureRecognizer(target: self, action: #selector(dismissSelf))
        view.addGestureRecognizer(tapBg)

        sheetView.translatesAutoresizingMaskIntoConstraints = false
        sheetView.backgroundColor = UIColor(red: 0.09, green: 0.10, blue: 0.13, alpha: 1)
        sheetView.layer.cornerRadius = 18
        view.addSubview(sheetView)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Chia sẻ video"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        sheetView.addSubview(titleLabel)

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textColor = UIColor(red: 0.45, green: 0.85, blue: 0.65, alpha: 1)
        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.textAlignment = .center
        sheetView.addSubview(statusLabel)

        let copyBtn = makeActionButton(title: "Sao chép liên kết", tag: 0)
        let saveBtn = makeActionButton(title: "Lưu vào Ảnh", tag: 1)
        let cancelBtn = makeActionButton(title: "Đóng", tag: 2)

        let stack = UIStackView(arrangedSubviews: [copyBtn, saveBtn, cancelBtn])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 10
        sheetView.addSubview(stack)

        NSLayoutConstraint.activate([
            sheetView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sheetView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sheetView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheetView.heightAnchor.constraint(equalToConstant: 210),

            titleLabel.topAnchor.constraint(equalTo: sheetView.topAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: sheetView.centerXAnchor),

            stack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 22),
            stack.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor, constant: -16),
            stack.heightAnchor.constraint(equalToConstant: 56),

            statusLabel.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 16),
            statusLabel.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor, constant: -16),
        ])
    }

    private func makeActionButton(title: String, tag: Int) -> UIButton {
        let btn = UIButton(type: .system)
        btn.tag = tag
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        btn.titleLabel?.numberOfLines = 2
        btn.titleLabel?.textAlignment = .center
        btn.backgroundColor = UIColor(white: 0.18, alpha: 1)
        btn.layer.cornerRadius = 12
        btn.addTarget(self, action: #selector(handleAction(_:)), for: .touchUpInside)
        return btn
    }

    @objc private func handleAction(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            UIPasteboard.general.string = video.streamURL.absoluteString
            statusLabel.text = "Đã sao chép đường dẫn video"
        case 1:
            saveToPhotoLibrary()
        default:
            dismissSelf()
        }
    }

    private func saveToPhotoLibrary() {
        if let cached = VideoCacheManager.shared.cachedFileURL(for: video.streamURL) {
            PHPhotoLibrary.requestAuthorization { status in
                guard status == .authorized else {
                    DispatchQueue.main.async {
                        self.statusLabel.text = "Chưa có quyền truy cập Ảnh"
                    }
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: cached)
                }) { ok, _ in
                    DispatchQueue.main.async {
                        self.statusLabel.text = ok ? "Đã lưu vào Thư viện Ảnh" : "Không thể lưu video"
                    }
                }
            }
        } else {
            statusLabel.text = "Video đang được cache, hãy xem hết trước khi lưu"
        }
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }
}
