// Lightweight editor preview, draggable sticker overlays and draft export for iOS 12+.
// Stickers are currently preview-only; the exporter merges source clips without compositing them.

import AVFoundation
import Photos
import UIKit

final class StickerOverlayEditorViewController: UIViewController {
    private let segments: [URL]
    private let speedRate: Float
    private let soundTitle: String
    private var stickerLabels: [UILabel] = []
    private let captionField = UITextField()
    private let exportStatusLabel = UILabel()
    private let previewContainer = UIView()
    private let previewLayer = AVPlayerLayer()
    private var previewPlayer: AVPlayer?
    private var playbackObserver: NSObjectProtocol?

    init(segments: [URL], speedRate: Float, soundTitle: String) {
        self.segments = segments
        self.speedRate = speedRate
        self.soundTitle = soundTitle
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    deinit {
        if let observer = playbackObserver { NotificationCenter.default.removeObserver(observer) }
        previewPlayer?.pause()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        buildUI()
        setupPreview()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer.frame = previewContainer.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        previewPlayer?.pause()
    }

    private func buildUI() {
        let closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setTitle("Đóng", for: .normal)
        closeButton.setTitleColor(AppTheme.cyan, for: .normal)
        closeButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        closeButton.addTarget(self, action: #selector(closeEditor), for: .touchUpInside)
        view.addSubview(closeButton)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Chỉnh sửa video · \(segments.count) đoạn · \(speedRate)x"
        title.textColor = .white
        title.font = .systemFont(ofSize: 15, weight: .bold)
        view.addSubview(title)

        previewContainer.translatesAutoresizingMaskIntoConstraints = false
        previewContainer.backgroundColor = .black
        previewContainer.layer.cornerRadius = 12
        previewContainer.clipsToBounds = true
        view.addSubview(previewContainer)
        previewLayer.videoGravity = .resizeAspect
        previewContainer.layer.addSublayer(previewLayer)

        let hint = UILabel()
        hint.translatesAutoresizingMaskIntoConstraints = false
        hint.text = "Xem trước đoạn đầu · Nhãn dán/âm thanh tuỳ chọn chưa được trộn vào file xuất"
        hint.textColor = AppTheme.secondaryText
        hint.font = .systemFont(ofSize: 10)
        hint.numberOfLines = 2
        hint.textAlignment = .center
        view.addSubview(hint)

        let addStickerBtn = UIButton(type: .system)
        addStickerBtn.translatesAutoresizingMaskIntoConstraints = false
        addStickerBtn.setTitle("+ Thêm nhãn dán", for: .normal)
        addStickerBtn.setTitleColor(.white, for: .normal)
        addStickerBtn.backgroundColor = AppTheme.elevated
        addStickerBtn.layer.cornerRadius = 10
        addStickerBtn.addTarget(self, action: #selector(addSticker), for: .touchUpInside)
        view.addSubview(addStickerBtn)

        captionField.translatesAutoresizingMaskIntoConstraints = false
        captionField.placeholder = "Nhập mô tả video #xuhuong..."
        captionField.textColor = .white
        captionField.backgroundColor = AppTheme.surface
        captionField.layer.cornerRadius = 10
        captionField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 40))
        captionField.leftViewMode = .always
        view.addSubview(captionField)

        let exportBtn = UIButton(type: .system)
        exportBtn.translatesAutoresizingMaskIntoConstraints = false
        exportBtn.setTitle("Xuất & Lưu bản nháp", for: .normal)
        exportBtn.setTitleColor(.white, for: .normal)
        exportBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        exportBtn.backgroundColor = AppTheme.accent
        exportBtn.layer.cornerRadius = 12
        exportBtn.addTarget(self, action: #selector(exportVideo), for: .touchUpInside)
        view.addSubview(exportBtn)

        exportStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        exportStatusLabel.textColor = AppTheme.cyan
        exportStatusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        exportStatusLabel.textAlignment = .center
        exportStatusLabel.numberOfLines = 2
        view.addSubview(exportStatusLabel)

        NSLayoutConstraint.activate([
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            closeButton.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            previewContainer.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 14),
            previewContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            previewContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            previewContainer.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.43),
            hint.topAnchor.constraint(equalTo: previewContainer.bottomAnchor, constant: 6),
            hint.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            hint.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor),
            addStickerBtn.topAnchor.constraint(equalTo: hint.bottomAnchor, constant: 10),
            addStickerBtn.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            addStickerBtn.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor),
            addStickerBtn.heightAnchor.constraint(equalToConstant: 42),
            captionField.topAnchor.constraint(equalTo: addStickerBtn.bottomAnchor, constant: 10),
            captionField.leadingAnchor.constraint(equalTo: addStickerBtn.leadingAnchor),
            captionField.trailingAnchor.constraint(equalTo: addStickerBtn.trailingAnchor),
            captionField.heightAnchor.constraint(equalToConstant: 42),
            exportBtn.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            exportBtn.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            exportBtn.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor),
            exportBtn.heightAnchor.constraint(equalToConstant: 48),
            exportStatusLabel.bottomAnchor.constraint(equalTo: exportBtn.topAnchor, constant: -8),
            exportStatusLabel.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor),
            exportStatusLabel.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor)
        ])
    }

    private func setupPreview() {
        guard let firstSegment = segments.first else { return }
        let player = AVPlayer(url: firstSegment)
        previewPlayer = player
        previewLayer.player = player
        playbackObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { [weak player] _ in
            player?.seek(to: .zero)
            player?.play()
        }
        player.play()
    }

    @objc private func closeEditor() { dismiss(animated: true) }

    @objc private func addSticker() {
        guard previewContainer.bounds.width > 0, previewContainer.bounds.height > 0 else { return }
        let label = UILabel(frame: CGRect(x: previewContainer.bounds.midX - 42, y: previewContainer.bounds.midY - 42, width: 84, height: 84))
        label.text = ["❤️", "🔥", "⭐", "🎉", "✨"][stickerLabels.count % 5]
        label.font = .systemFont(ofSize: 48)
        label.textAlignment = .center
        label.isUserInteractionEnabled = true
        label.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:))))
        label.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:))))
        label.addGestureRecognizer(UIRotationGestureRecognizer(target: self, action: #selector(handleRotate(_:))))
        previewContainer.addSubview(label)
        stickerLabels.append(label)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let target = gesture.view else { return }
        let delta = gesture.translation(in: previewContainer)
        target.center = CGPoint(x: target.center.x + delta.x, y: target.center.y + delta.y)
        gesture.setTranslation(.zero, in: previewContainer)
    }

    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let target = gesture.view else { return }
        target.transform = target.transform.scaledBy(x: gesture.scale, y: gesture.scale)
        gesture.scale = 1
    }

    @objc private func handleRotate(_ gesture: UIRotationGestureRecognizer) {
        guard let target = gesture.view else { return }
        target.transform = target.transform.rotated(by: gesture.rotation)
        gesture.rotation = 0
    }

    private func saveToPhotos(_ url: URL) {
        let completion: (PHAuthorizationStatus) -> Void = { [weak self] status in
            guard status == .authorized else {
                DispatchQueue.main.async { self?.exportStatusLabel.text = "Bản nháp đã lưu; quyền ghi vào Ảnh chưa được cấp." }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            }) { success, error in
                DispatchQueue.main.async {
                    if success {
                        self?.exportStatusLabel.text = "Đã lưu bản nháp và thêm video vào Ảnh."
                    } else {
                        self?.exportStatusLabel.text = "Bản nháp đã lưu; không thể thêm vào Ảnh: \(error?.localizedDescription ?? "lỗi không xác định")"
                    }
                }
            }
        }
        if #available(iOS 14.0, *) {
            PHPhotoLibrary.requestAuthorization(for: .addOnly, handler: completion)
        } else {
            PHPhotoLibrary.requestAuthorization(completion)
        }
    }

    @objc private func exportVideo() {
        guard !segments.isEmpty else { return }
        exportStatusLabel.text = "Đang ghép video 720p..."
        VideoCompositionExporter.mergeSegments(segments, speedRate: speedRate) { [weak self] url in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard let url = url else {
                    self.exportStatusLabel.text = "Không thể xuất video. Kiểm tra tệp nguồn và dung lượng trống."
                    return
                }
                do {
                    let draftsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        .appendingPathComponent("Drafts", isDirectory: true)
                    try FileManager.default.createDirectory(at: draftsDirectory, withIntermediateDirectories: true)
                    let draftID = UUID().uuidString
                    let persistentURL = draftsDirectory.appendingPathComponent("tiklite_\(draftID).mp4")
                    try FileManager.default.copyItem(at: url, to: persistentURL)
                    LocalSQLiteStore.shared.saveDraft(
                        id: draftID,
                        filePath: persistentURL.path,
                        caption: self.captionField.text ?? "",
                        soundTitle: self.soundTitle
                    )
                    try? FileManager.default.removeItem(at: url)
                    self.exportStatusLabel.text = "Đã xuất video và lưu vào Bản nháp trên thiết bị."
                    if AppSettings.shared.saveToPhotos {
                        self.saveToPhotos(persistentURL)
                    }
                } catch {
                    self.exportStatusLabel.text = "Xuất xong nhưng không lưu được bản nháp: \(error.localizedDescription)"
                }
            }
        }
    }
}
