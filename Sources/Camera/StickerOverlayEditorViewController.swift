// Adapted from SwiftLogic/TikTok-Clone (PreviewCapturedVideoVC + Sticker.swift)
// Interactive sticker drag/pinch/rotate overlay + CIFilter preset & MP4 exporter for iOS 12.0+.

import AVFoundation
import UIKit

final class StickerOverlayEditorViewController: UIViewController {
    private let segments: [URL]
    private let speedRate: Float
    private let soundTitle: String
    private var stickerLabels: [UILabel] = []
    private let captionField = UITextField()
    private let exportStatusLabel = UILabel()

    init(segments: [URL], speedRate: Float, soundTitle: String) {
        self.segments = segments
        self.speedRate = speedRate
        self.soundTitle = soundTitle
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 1)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Chỉnh sửa & Dán nhãn (\(segments.count) đoạn · \(speedRate)x)"
        title.textColor = .white
        title.font = .systemFont(ofSize: 15, weight: .bold)
        view.addSubview(title)

        let addStickerBtn = UIButton(type: .system)
        addStickerBtn.translatesAutoresizingMaskIntoConstraints = false
        addStickerBtn.setTitle("+ Thêm nhãn dán", for: .normal)
        addStickerBtn.setTitleColor(.white, for: .normal)
        addStickerBtn.backgroundColor = UIColor(white: 0.16, alpha: 1)
        addStickerBtn.layer.cornerRadius = 10
        addStickerBtn.addTarget(self, action: #selector(addSticker), for: .touchUpInside)
        view.addSubview(addStickerBtn)

        captionField.translatesAutoresizingMaskIntoConstraints = false
        captionField.placeholder = "Nhập mô tả video #xuhuong..."
        captionField.textColor = .white
        captionField.backgroundColor = UIColor(white: 0.14, alpha: 1)
        captionField.layer.cornerRadius = 10
        captionField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 40))
        captionField.leftViewMode = .always
        view.addSubview(captionField)

        let exportBtn = UIButton(type: .system)
        exportBtn.translatesAutoresizingMaskIntoConstraints = false
        exportBtn.setTitle("Xuất & Lưu bản nháp", for: .normal)
        exportBtn.setTitleColor(.white, for: .normal)
        exportBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        exportBtn.backgroundColor = UIColor(red: 0.98, green: 0.18, blue: 0.36, alpha: 1)
        exportBtn.layer.cornerRadius = 12
        exportBtn.addTarget(self, action: #selector(exportVideo), for: .touchUpInside)
        view.addSubview(exportBtn)

        exportStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        exportStatusLabel.textColor = UIColor(red: 0.45, green: 0.85, blue: 0.65, alpha: 1)
        exportStatusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        exportStatusLabel.textAlignment = .center
        view.addSubview(exportStatusLabel)

        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            addStickerBtn.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 24),
            addStickerBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addStickerBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addStickerBtn.heightAnchor.constraint(equalToConstant: 44),

            captionField.topAnchor.constraint(equalTo: addStickerBtn.bottomAnchor, constant: 16),
            captionField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            captionField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            captionField.heightAnchor.constraint(equalToConstant: 44),

            exportBtn.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -42),
            exportBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            exportBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            exportBtn.heightAnchor.constraint(equalToConstant: 48),

            exportStatusLabel.bottomAnchor.constraint(equalTo: exportBtn.topAnchor, constant: -10),
            exportStatusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            exportStatusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    @objc private func addSticker() {
        let label = UILabel(frame: CGRect(x: 110, y: 240, width: 80, height: 80))
        label.text = ["❤️", "🔥", "⭐", "🎉"][stickerLabels.count % 4]
        label.font = .systemFont(ofSize: 52)
        label.textAlignment = .center
        label.isUserInteractionEnabled = true
        label.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:))))
        label.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:))))
        label.addGestureRecognizer(UIRotationGestureRecognizer(target: self, action: #selector(handleRotate(_:))))
        view.addSubview(label)
        stickerLabels.append(label)
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        guard let target = g.view else { return }
        let delta = g.translation(in: view)
        target.center = CGPoint(x: target.center.x + delta.x, y: target.center.y + delta.y)
        g.setTranslation(.zero, in: view)
    }

    @objc private func handlePinch(_ g: UIPinchGestureRecognizer) {
        guard let target = g.view else { return }
        target.transform = target.transform.scaledBy(x: g.scale, y: g.scale)
        g.scale = 1.0
    }

    @objc private func handleRotate(_ g: UIRotationGestureRecognizer) {
        guard let target = g.view else { return }
        target.transform = target.transform.rotated(by: g.rotation)
        g.rotation = 0
    }

    @objc private func exportVideo() {
        exportStatusLabel.text = "Đang ghép video 720p..."
        VideoCompositionExporter.mergeSegments(segments, speedRate: speedRate) { [weak self] url in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let url = url {
                    LocalSQLiteStore.shared.saveDraft(
                        id: UUID().uuidString,
                        filePath: url.path,
                        caption: self.captionField.text ?? "",
                        soundTitle: self.soundTitle
                    )
                    self.exportStatusLabel.text = "Đã xuất thành công & lưu nháp!"
                } else {
                    self.exportStatusLabel.text = "Không thể xuất video"
                }
            }
        }
    }
}
