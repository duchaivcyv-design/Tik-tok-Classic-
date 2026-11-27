// Adapted from SwiftLogic/TikTok-Clone (CreatePostVC + SegmentedProgressView + VideoSpeedView)
// Multi-segment AVFoundation camera recorder with speed preset & segmented bar for iOS 12.0+.

import AVFoundation
import UIKit

final class MultiClipRecorderViewController: UIViewController, AVCaptureFileOutputRecordingDelegate {
    private let captureSession = AVCaptureSession()
    private let movieOutput = AVCaptureMovieFileOutput()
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
        setupCameraSession()
        setupOverlayUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    private func setupCameraSession() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .hd1280x720

        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
           let videoInput = try? AVCaptureDeviceInput(device: device),
           captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        }
        if let mic = AVCaptureDevice.default(for: .audio),
           let micInput = try? AVCaptureDeviceInput(device: mic),
           captureSession.canAddInput(micInput) {
            captureSession.addInput(micInput)
        }
        if captureSession.canAddOutput(movieOutput) {
            captureSession.addOutput(movieOutput)
        }
        captureSession.commitConfiguration()

        let preview = AVCaptureVideoPreviewLayer(session: captureSession)
        preview.videoGravity = .resizeAspectFill
        view.layer.insertSublayer(preview, at: 0)
        previewLayer = preview

        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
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
        if error == nil {
            recordedSegments.append(outputFileURL)
        }
    }

    @objc private func openSoundPicker() {
        let picker = SoundsPickerViewController { [weak self] track in
            self?.selectedSound = track
        }
        present(picker, animated: true)
    }

    @objc private func openEditor() {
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
        captureSession.stopRunning()
        dismiss(animated: true)
    }
}
