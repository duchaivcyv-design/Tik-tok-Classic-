// Adapted from SwiftLogic/TikTok-Clone (SoundsVC.swift + SoundsCell.swift)
// Trending music track selector for iOS 12.0+.

import UIKit

struct LiteSoundTrack {
    let id: String
    let title: String
    let artist: String
    let durationLabel: String
}

final class SoundsPickerViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let tracks: [LiteSoundTrack] = [
        LiteSoundTrack(id: "s1", title: "Nhạc nền Chill Acoustic", artist: "@saigon.chill", durationLabel: "0:15"),
        LiteSoundTrack(id: "s2", title: "Lofi Beat Cafe - Mix", artist: "@streetfood.vn", durationLabel: "0:30"),
        LiteSoundTrack(id: "s3", title: "Synthwave Pulse 2026", artist: "@tech.ios12", durationLabel: "0:15"),
        LiteSoundTrack(id: "s4", title: "Mưa Phố Đêm (Lite Cut)", artist: "@indie.vn", durationLabel: "0:20"),
    ]
    private let onSelect: (LiteSoundTrack) -> Void
    private let tableView = UITableView()

    init(onSelect: @escaping (LiteSoundTrack) -> Void) {
        self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 1)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tracks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "SoundCell")
        let t = tracks[indexPath.row]
        cell.backgroundColor = .clear
        cell.textLabel?.text = "♪ \(t.title)"
        cell.textLabel?.textColor = .white
        cell.detailTextLabel?.text = "\(t.artist) · \(t.durationLabel)"
        cell.detailTextLabel?.textColor = UIColor(white: 0.65, alpha: 1)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onSelect(tracks[indexPath.row])
        dismiss(animated: true)
    }
}
