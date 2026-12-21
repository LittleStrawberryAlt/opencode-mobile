import UIKit

/// Temporary diagnostic for the send-path stack overflow: a global depth
/// counter turns unbounded reduce recursion into an on-screen report naming
/// the recent actions. Remove once the recursion is fixed.
enum RecursionDiagnostics {
  nonisolated(unsafe) private static var depth = 0
  nonisolated(unsafe) private static var recent: [String] = []
  nonisolated(unsafe) private static var reported = false
  /// The main thread's 1 MB stack overflows after ~3 reduce periods here (each
  /// has huge Swift frames), so the report must fire at depth 4, not 40.
  static let limit = 4

  /// Counts one reducer entry; false means the recursion budget is spent and
  /// the caller must return a no-op.
  static func enter(_ label: String) -> Bool {
    depth += 1
    recent.append(label)
    if recent.count > 48 { recent.removeFirst(recent.count - 48) }
    if depth >= limit {
      report("reduce recursion at depth \(depth)")
      return false
    }
    return true
  }

  static func exit() { depth = max(0, depth - 1) }

  static func report(_ message: String) {
    guard !reported else { return }
    reported = true
    let trail = recent.suffix(40).joined(separator: "\n")
    let detail = "\(message)\n\(trail)"
    AppLog.app.error("Recursion: \(detail)")
    NSLog("OPENCODE_RECURSION %@", detail)
    UserDefaults.standard.set(detail, forKey: "RecursionDiagnostics.last")
    DispatchQueue.main.async {
      guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
            let window = scene.windows.first(where: { $0.isKeyWindow }) ?? scene.windows.first,
            var presenter = window.rootViewController else { return }
      while let next = presenter.presentedViewController { presenter = next }
      let alert = UIAlertController(title: "Reduce recursion", message: detail, preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: "OK", style: .default))
      presenter.present(alert, animated: false)
    }
  }
}
