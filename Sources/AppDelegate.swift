// Merged & adapted from cloudinary/video_feed_ios + dks333/Tiktok-Clone
// Added full iOS 12.0+ UIWindow bootstrap without requiring SceneDelegate.

import AVFoundation
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        configureAudioSession()

        // iOS 12.0 fallback & direct root window initialization
        if #available(iOS 13.0, *) {
            if application.connectedScenes.isEmpty {
                setupRootWindow()
            }
        } else {
            setupRootWindow()
        }
        return true
    }

    private func setupRootWindow() {
        let win = UIWindow(frame: UIScreen.main.bounds)
        win.backgroundColor = .black
        win.rootViewController = LiteTabBarController()
        win.makeKeyAndVisible()
        self.window = win
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        VideoPlayerPool.shared.trimMemory()
        VideoCacheManager.shared.clearMemoryOnly()
    }
}
