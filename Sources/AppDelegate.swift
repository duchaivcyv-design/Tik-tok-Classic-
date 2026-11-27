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
        NetworkAdaptiveEngine.shared.forceDataSaverMode = AppSettings.shared.dataSaver
        setupRootWindow()
        return true
    }

    private func setupRootWindow() {
        let appWindow = UIWindow(frame: UIScreen.main.bounds)
        appWindow.backgroundColor = AppTheme.background
        appWindow.rootViewController = LiteTabBarController()
        if #available(iOS 13.0, *) {
            appWindow.overrideUserInterfaceStyle = .dark
        }
        appWindow.makeKeyAndVisible()
        window = appWindow
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Audio playback remains available with the system's current session.
        }
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        VideoPlayerPool.shared.trimMemory()
        VideoCacheManager.shared.clearMemoryOnly()
    }

    func applicationWillResignActive(_ application: UIApplication) {
        VideoPlayerPool.shared.pauseAll()
    }
}
