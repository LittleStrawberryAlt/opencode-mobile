import UIKit

/// Temporary diagnostic for the send-path stack overflow: a ring of recent
/// reducer entries turns the loop into an on-screen report. The loop re-enters
/// the same action nested, so three identical nested entries is the signal;
/// depth alone false-fires on legitimate `.send` chains. Remove once fixed.
enum RecursionDiagnostics {
  nonisolated(unsafe) private static var depth = 0
  nonisolated(unsafe) private static var recent: [String] = []
  nonisolated(unsafe) private static var reported = false
  static let hardLimit = 120

  /// Counts one reducer entry; false means the caller should return a no-op.
  /// `label` is the action description only: the loop re-enters the same
  /// action from different reducers, so the site must not be part of the key.
  static func enter(_ label: String) -> Bool {
    depth += 1
    recent.append(label)
    if recent.count > 64 { recent.removeFirst(recent.count - 64) }
    if depth >= hardLimit {
      report("reduce depth \(depth)")
      return false
    }
    let tail = recent.suffix(3)
    if tail.count == 3, tail[0] == tail[1], tail[1] == tail[2] {
      report("same action nested 3×: \(label)")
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
