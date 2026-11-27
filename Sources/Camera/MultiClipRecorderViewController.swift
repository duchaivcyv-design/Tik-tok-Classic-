// Adapted from SwiftLogic/TikTok-Clone (CreatePostVC + SegmentedProgressView + VideoSpeedView)
// Multi-segment AVFoundation camera recorder with speed preset & segmented bar for iOS 12.0+.

import AVFoundation
import MobileCoreServices
import UIKit

final class MultiClipRecorderViewController: UIViewController, AVCaptureFileOutputRecordingDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private let captureSession = AVCaptureSession()
    private let movieOutput = AVCaptureMovieFileOutput()
    private let sessionQueue = DispatchQueue(label: "com.tiklite.camera.session")
    private var isSessionConfigured = false
    private var isFinalizingSegment = false
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var recordedSegments: [URL] = []
    private var selectedSpeed: Float = 1.0
    private var selectedSound: LiteSoundTrack?

    private let progressTrack = UIView()
    private let progressFill = UIView()
    private let recordButton = UIButton(type: .custom)
    private let statusLabel = UILabel()
    private var progressTimer: Timer?
    private var elapsedSeconds: Double = 0
    private let maxDuration: Double = 15.0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupOverlayUI()
        requestCameraAndMicrophoneAccess()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard isSessionConfigured else { return }
        sessionQueue.async { [weak self] in
            guard let self = self, !self.captureSession.isRunning else { return }
            self.captureSession.startRunning()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sessionQueue.async { [weak self] in
            guard let self = self, self.captureSession.isRunning else { return }
            self.captureSession.stopRunning()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    private func requestCameraAndMicrophoneAccess() {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] videoGranted in
            AVCaptureDevice.requestAccess(for: .audio) { audioGranted in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    guard videoGranted && audioGranted else {
                        self.showMessage("TikLite cần quyền Camera và Micro để quay video. Bạn vẫn có thể chọn video có sẵn từ Thư viện.", title: "Thiếu quyền truy cập")
                        return
                    }
                    self.setupCameraSession()
                }
            }
        }
    }

    private func setupCameraSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, !self.isSessionConfigured else { return }
            self.captureSession.beginConfiguration()
            self.captureSession.sessionPreset = .hd1280x720

            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
               let videoInput = try? AVCaptureDeviceInput(device: device),
               self.captureSession.canAddInput(videoInput) {
                self.captureSession.addInput(videoInput)
            }
            if let mic = AVCaptureDevice.default(for: .audio),
               let micInput = try? AVCaptureDeviceInput(device: mic),
               self.captureSession.canAddInput(micInput) {
                self.captureSession.addInput(micInput)
            }
            if self.captureSession.canAddOutput(self.movieOutput) {
                self.captureSession.addOutput(self.movieOutput)
            }
            self.captureSession.commitConfiguration()
            self.isSessionConfigured = true
            self.captureSession.startRunning()

            DispatchQueue.main.async {
                let preview = AVCaptureVideoPreviewLayer(session: self.captureSession)
                preview.videoGravity = .resizeAspectFill
                self.view.layer.insertSublayer(preview, at: 0)
                self.previewLayer = preview
                preview.frame = self.view.bounds
            }
        }
    }

    private func setupOverlayUI() {
        progressTrack.translatesAutoresizingMaskIntoConstraints = false
        progressTrack.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        progressTrack.layer.cornerRadius = 2.5
        view.addSubview(progressTrack)

        progressFill.backgroundColor = UIColor(red: 0.98, green: 0.22, blue: 0.42, alpha: 1)
        progressFill.layer.cornerRadius = 2.5
        progressTrack.addSubview(progressFill)

        let closeBtn = UIButton(type: .system)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.setTitle("Đóng", for: .normal)
        closeBtn.setTitleColor(.white, for: .normal)
        closeBtn.addTarget(self, action: #selector(closeRecorder), for: .touchUpInside)
        view.addSubview(closeBtn)

        let galleryBtn = UIButton(type: .system)
        galleryBtn.translatesAutoresizingMaskIntoConstraints = false
        galleryBtn.setTitle("Thư viện", for: .normal)
        galleryBtn.setTitleColor(.white, for: .normal)
        galleryBtn.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        galleryBtn.addTarget(self, action: #selector(openGallery), for: .touchUpInside)
        view.addSubview(galleryBtn)

        let soundBtn = UIButton(type: .system)
        soundBtn.translatesAutoresizingMaskIntoConstraints = false
        soundBtn.setTitle("♪ Chọn nhạc", for: .normal)
        soundBtn.setTitleColor(.white, for: .normal)
        soundBtn.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        soundBtn.layer.cornerRadius = 14
        soundBtn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        soundBtn.addTarget(self, action: #selector(openSoundPicker), for: .touchUpInside)
        view.addSubview(soundBtn)

        let speedControl = UISegmentedControl(items: ["0.5x", "1x", "2x"])
        speedControl.translatesAutoresizingMaskIntoConstraints = false
        speedControl.selectedSegmentIndex = 1
        speedControl.tintColor = .white
        speedControl.addTarget(self, action: #selector(speedChanged(_:)), for: .valueChanged)
        view.addSubview(speedControl)

        recordButton.translatesAutoresizingMaskIntoConstraints = false
        recordButton.backgroundColor = UIColor(red: 0.98, green: 0.18, blue: 0.36, alpha: 1)
        recordButton.layer.cornerRadius = 34
        recordButton.layer.borderWidth = 4
        recordButton.layer.borderColor = UIColor.white.cgColor
        recordButton.addTarget(self, action: #selector(toggleRecord), for: .touchUpInside)
        view.addSubview(recordButton)

        let nextBtn = UIButton(type: .system)
        nextBtn.translatesAutoresizingMaskIntoConstraints = false
        nextBtn.setTitle("Tiếp", for: .normal)
        nextBtn.setTitleColor(.white, for: .normal)
        nextBtn.backgroundColor = UIColor(red: 0.16, green: 0.56, blue: 0.96, alpha: 1)
        nextBtn.layer.cornerRadius = 14
        nextBtn.contentEdgeInsets = UIEdgeInsets(top: 8, left: 14, bottom: 8, right: 14)
        nextBtn.addTarget(self, action: #selector(openEditor), for: .touchUpInside)
        view.addSubview(nextBtn)

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textColor = .white
        statusLabel.font = .monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        statusLabel.text = "00:00 / 00:15"
        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            progressTrack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            progressTrack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            progressTrack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            progressTrack.heightAnchor.constraint(equalToConstant: 5),

            closeBtn.topAnchor.constraint(equalTo: progressTrack.bottomAnchor, constant: 12),
            closeBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            galleryBtn.centerYAnchor.constraint(equalTo: closeBtn.centerYAnchor),
            galleryBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),

            soundBtn.centerYAnchor.constraint(equalTo: closeBtn.centerYAnchor),
            soundBtn.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            statusLabel.topAnchor.constraint(equalTo: soundBtn.bottomAnchor, constant: 8),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            speedControl.bottomAnchor.constraint(equalTo: recordButton.topAnchor, constant: -18),
            speedControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            speedControl.widthAnchor.constraint(equalToConstant: 200),

            recordButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.widthAnchor.constraint(equalToConstant: 68),
            recordButton.heightAnchor.constraint(equalToConstant: 68),

            nextBtn.centerYAnchor.constraint(equalTo: recordButton.centerYAnchor),
            nextBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    @objc private func speedChanged(_ sender: UISegmentedControl) {
        let presets: [Float] = [0.5, 1.0, 2.0]
        selectedSpeed = presets[sender.selectedSegmentIndex]
    }

    @objc private func toggleRecord() {
        if movieOutput.isRecording {
            movieOutput.stopRecording()
            progressTimer?.invalidate()
            recordButton.layer.cornerRadius = 34
        } else {
            let outURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("clip_\(UUID().uuidString).mov")
            movieOutput.startRecording(to: outURL, recordingDelegate: self)
            recordButton.layer.cornerRadius = 14
            progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                self.elapsedSeconds += 0.1
                let ratio = min(1.0, self.elapsedSeconds / self.maxDuration)
                self.progressFill.frame = CGRect(
                    x: 0,
                    y: 0,
                    width: self.progressTrack.bounds.width * CGFloat(ratio),
                    height: 5
                )
                self.statusLabel.text = String(format: "%02d:%02d / 00:15", Int(self.elapsedSeconds) / 60, Int(self.elapsedSeconds) % 60)
                if self.elapsedSeconds >= self.maxDuration {
                    self.toggleRecord()
                }
            }
        }
    }

    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.isFinalizingSegment = false
            if error == nil {
                self.recordedSegments.append(outputFileURL)
                self.statusLabel.text = "Đã ghi \(self.recordedSegments.count) đoạn · Có thể chọn Thư viện hoặc Tiếp"
            } else {
                self.statusLabel.text = "Không thể lưu đoạn video: \(error?.localizedDescription ?? "lỗi ghi hình")"
            }
        }
    }

    @objc private func openGallery() {
        guard !movieOutput.isRecording && !isFinalizingSegment else {
            statusLabel.text = "Hãy dừng và đợi đoạn video hiện tại lưu xong trước khi mở Thư viện."
            return
        }
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
            statusLabel.text = "Thư viện Ảnh không khả dụng trên thiết bị này."
            return
        }
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.mediaTypes = [kUTTypeMovie as String]
        picker.videoQuality = .typeHigh
        picker.delegate = self
        present(picker, animated: true)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        guard let sourceURL = info[.mediaURL] as? URL else {
            statusLabel.text = "Không đọc được tệp video đã chọn."
            return
        }
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ImportedClips", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let destination = directory.appendingPathComponent("import_\(UUID().uuidString).mov")
            try FileManager.default.copyItem(at: sourceURL, to: destination)
            recordedSegments.append(destination)
            statusLabel.text = "Đã thêm video từ thư viện · \(recordedSegments.count) đoạn"
        } catch {
            statusLabel.text = "Không thể nhập video: \(error.localizedDescription)"
        }
    }

    @objc private func openSoundPicker() {
        let picker = SoundsPickerViewController { [weak self] track in
            self?.selectedSound = track
        }
        present(picker, animated: true)
    }

    @objc private func openEditor() {
        if movieOutput.isRecording {
            toggleRecord()
            statusLabel.text = "Đang hoàn tất đoạn video. Nhấn Tiếp một lần nữa sau khi lưu xong."
            return
        }
        guard !isFinalizingSegment else {
            statusLabel.text = "Đang hoàn tất đoạn video. Vui lòng đợi rồi nhấn Tiếp."
            return
        }
        guard !recordedSegments.isEmpty else {
            statusLabel.text = "Hãy quay ít nhất 1 đoạn"
            return
        }
        let editor = StickerOverlayEditorViewController(
            segments: recordedSegments,
            speedRate: selectedSpeed,
            soundTitle: selectedSound?.title ?? "Âm thanh gốc"
        )
        present(editor, animated: true)
    }

    @objc private func closeRecorder() {
        sessionQueue.async { [weak self] in self?.captureSession.stopRunning() }
        dismiss(animated: true)
    }
}
