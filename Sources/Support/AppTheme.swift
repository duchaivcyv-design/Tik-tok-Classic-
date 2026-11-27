import UIKit

/// Shared palette. Kept independent of iOS 13 dynamic system colors so the app
/// remains buildable with the iOS 12 deployment target.
enum AppTheme {
    static let background = UIColor(red: 0.035, green: 0.043, blue: 0.058, alpha: 1)
    static let surface = UIColor(red: 0.085, green: 0.098, blue: 0.125, alpha: 1)
    static let elevated = UIColor(red: 0.13, green: 0.145, blue: 0.18, alpha: 1)
    static let accent = UIColor(red: 0.98, green: 0.20, blue: 0.39, alpha: 1)
    static let cyan = UIColor(red: 0.12, green: 0.87, blue: 0.91, alpha: 1)
    static let secondaryText = UIColor(white: 0.68, alpha: 1)
    static let separator = UIColor(white: 0.20, alpha: 1)
}

extension UIViewController {
    func showMessage(_ message: String, title: String = "TikLite") {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Đóng", style: .default))
        present(alert, animated: true)
    }
}
