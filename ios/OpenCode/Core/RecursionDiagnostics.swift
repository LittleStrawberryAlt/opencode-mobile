import UIKit

/// Temporary diagnostic for the send-path stack overflow: when a reducer
/// body is built recursively, say where on screen instead of overflowing
/// the stack. Remove once the recursion is fixed.
@MainActor
enum RecursionDiagnostics {
  /// The action being handled when the re-entrant body build started.
  static var pendingAction = "-"

  static func reportRecursiveBuild(_ message: String) {
    let detail = "\(message)\naction: \(pendingAction)"
    AppLog.app.error("Recursive reducer body build: \(detail)")
    UserDefaults.standard.set(detail, forKey: "RecursionDiagnostics.last")
    DispatchQueue.main.async {
      guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
            let window = scene.windows.first(where: \.isKeyWindow),
            let root = window.rootViewController else { return }
      var presenter = root
      while let next = presenter.presentedViewController { presenter = next }
      let alert = UIAlertController(title: "Recursive body build", message: detail, preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: "OK", style: .default))
      presenter.present(alert, animated: false)
    }
  }
}
