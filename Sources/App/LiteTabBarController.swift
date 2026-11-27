// Adapted from dks333/Tiktok-Clone & SwiftLogic/TikTok-Clone MainTabBarController
// 5-tab TikTok Lite navigation using CoreGraphics UIGraphicsImageRenderer vector icons (iOS 12.0+).

import UIKit

final class LiteTabBarController: UITabBarController, UITabBarControllerDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        tabBar.barStyle = .black
        tabBar.isTranslucent = false
        tabBar.barTintColor = UIColor(white: 0.06, alpha: 1.0)
        tabBar.tintColor = .white
        tabBar.unselectedItemTintColor = UIColor(white: 0.55, alpha: 1.0)

        let feedVC = VideoFeedViewController()
        feedVC.tabBarItem = UITabBarItem(title: "Trang chủ", image: drawHomeIcon(size: 22), tag: 0)

        let discoverVC = UINavigationController(rootViewController: DiscoverViewController())
        discoverVC.navigationBar.barStyle = .black
        discoverVC.tabBarItem = UITabBarItem(title: "Khám phá", image: drawSearchIcon(size: 22), tag: 1)

        let createItem = UIViewController()
        createItem.tabBarItem = UITabBarItem(
            title: nil,
            image: drawCreatePlusIcon(size: 36).withRenderingMode(.alwaysOriginal),
            tag: 2
        )
        createItem.tabBarItem.imageInsets = UIEdgeInsets(top: 4, left: 0, bottom: -4, right: 0)

        let inboxVC = UINavigationController(rootViewController: InboxViewController())
        inboxVC.navigationBar.barStyle = .black
        inboxVC.tabBarItem = UITabBarItem(title: "Hộp thư", image: drawInboxIcon(size: 22), tag: 3)

        let profileVC = UINavigationController(rootViewController: LiteProfileViewController())
        profileVC.navigationBar.barStyle = .black
        profileVC.navigationBar.tintColor = AppTheme.cyan
        profileVC.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        profileVC.tabBarItem = UITabBarItem(title: "Tôi", image: drawGaugeIcon(size: 22), tag: 4)

        discoverVC.navigationBar.tintColor = AppTheme.cyan
        discoverVC.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        inboxVC.navigationBar.tintColor = AppTheme.cyan
        inboxVC.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        viewControllers = [feedVC, discoverVC, createItem, inboxVC, profileVC]
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "tiklite.didShowWelcomeAuth") {
            defaults.set(true, forKey: "tiklite.didShowWelcomeAuth")
            guard !KeychainTokenStore.shared.isAuthenticated else { return }
            let auth = LiteAuthViewController()
            auth.modalPresentationStyle = .fullScreen
            present(auth, animated: true)
        }
    }

    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        if viewController.tabBarItem.tag == 2 {
            let recorder = MultiClipRecorderViewController()
            recorder.modalPresentationStyle = .fullScreen
            present(recorder, animated: true)
            return false
        }
        return true
    }

    private func drawHomeIcon(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            let path = UIBezierPath()
            path.move(to: CGPoint(x: size * 0.5, y: size * 0.12))
            path.addLine(to: CGPoint(x: size * 0.88, y: size * 0.45))
            path.addLine(to: CGPoint(x: size * 0.78, y: size * 0.45))
            path.addLine(to: CGPoint(x: size * 0.78, y: size * 0.88))
            path.addLine(to: CGPoint(x: size * 0.22, y: size * 0.88))
            path.addLine(to: CGPoint(x: size * 0.22, y: size * 0.45))
            path.addLine(to: CGPoint(x: size * 0.12, y: size * 0.45))
            path.close()
            path.lineWidth = 1.8
            UIColor.white.setStroke()
            path.stroke()
        }
    }

    private func drawSearchIcon(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            let circle = UIBezierPath(ovalIn: CGRect(x: size * 0.14, y: size * 0.14, width: size * 0.54, height: size * 0.54))
            circle.lineWidth = 1.8
            UIColor.white.setStroke()
            circle.stroke()

            let handle = UIBezierPath()
            handle.move(to: CGPoint(x: size * 0.60, y: size * 0.60))
            handle.addLine(to: CGPoint(x: size * 0.86, y: size * 0.86))
            handle.lineWidth = 2.2
            handle.lineCapStyle = .round
            handle.stroke()
        }
    }

    private func drawCreatePlusIcon(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size + 12, height: size * 0.78))
        return renderer.image { _ in
            let w = size + 12
            let h = size * 0.78
            let cyanRect = UIBezierPath(roundedRect: CGRect(x: 2, y: 1, width: w - 8, height: h - 2), cornerRadius: 8)
            UIColor(red: 0.14, green: 0.92, blue: 0.92, alpha: 1).setFill()
            cyanRect.fill()

            let roseRect = UIBezierPath(roundedRect: CGRect(x: 6, y: 1, width: w - 8, height: h - 2), cornerRadius: 8)
            UIColor(red: 0.98, green: 0.18, blue: 0.36, alpha: 1).setFill()
            roseRect.fill()

            let centerRect = UIBezierPath(roundedRect: CGRect(x: 4, y: 1, width: w - 8, height: h - 2), cornerRadius: 8)
            UIColor.white.setFill()
            centerRect.fill()

            let plus = UIBezierPath()
            plus.move(to: CGPoint(x: w * 0.5, y: h * 0.25))
            plus.addLine(to: CGPoint(x: w * 0.5, y: h * 0.75))
            plus.move(to: CGPoint(x: w * 0.5 - 6, y: h * 0.5))
            plus.addLine(to: CGPoint(x: w * 0.5 + 6, y: h * 0.5))
            plus.lineWidth = 2.4
            plus.lineCapStyle = .round
            UIColor.black.setStroke()
            plus.stroke()
        }
    }

    private func drawInboxIcon(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            let rect = CGRect(x: size * 0.12, y: size * 0.18, width: size * 0.76, height: size * 0.58)
            let bubble = UIBezierPath(roundedRect: rect, cornerRadius: 5)
            bubble.lineWidth = 1.8
            UIColor.white.setStroke()
            bubble.stroke()
        }
    }

    private func drawGaugeIcon(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            let rect = CGRect(x: 2, y: 2, width: size - 4, height: size - 4)
            let circle = UIBezierPath(ovalIn: rect)
            circle.lineWidth = 1.8
            UIColor.white.setStroke()
            circle.stroke()

            let needle = UIBezierPath()
            needle.move(to: CGPoint(x: size * 0.5, y: size * 0.55))
            needle.addLine(to: CGPoint(x: size * 0.72, y: size * 0.30))
            needle.lineWidth = 2.0
            needle.lineCapStyle = .round
            needle.stroke()
        }
    }
}
