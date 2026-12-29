import UIKit

/// Temporary diagnostic for the send-path stack overflow. Only the window's
/// root reducer logs, once per send: `enterRoot` is the root's entry and the
/// `AppFeature.body` echo of that same send passes straight through. Every
/// logged send is compacted so the leaf case deep inside
/// `.home(.sessionDetail(.presented(...)))` stays visible, and a genuine
/// synchronous chain of nested sends is reported with its depth. Remove once
/// fixed.
enum RecursionDiagnostics {
  nonisolated(unsafe) private static var depth = 0
  nonisolated(unsafe) private static var nested = 0
  nonisolated(unsafe) private static var trail: [String] = []
  nonisolated(unsafe) private static var reported = false
  /// Nested sends this deep are the overflow loop, not a normal hand-off.
  static let nestedLimit = 24

  /// Root-reducer entry: counts and logs the send; false means return `.none`.
  static func enterRoot(_ description: String) -> Bool {
    depth += 1
    let label = compact(description)
    nested += 1
    trail.append(label)
    if trail.count > 48 { trail.removeFirst(trail.count - 48) }
    if nested >= nestedLimit {
      report("nested sends: \(nested)\n" + trail.suffix(16).joined(separator: "\n"))
      nested -= 1
      return false
    }
    // A loop that repeats one action shows up even before the depth limit.
    if trail.suffix(6).count(where: { $0 == label }) >= 3 {
      report("same send repeated at depth \(nested): \(label)\n" + trail.suffix(10).joined(separator: "\n"))
      nested -= 1
      return false
    }
    return true
  }

  static func exitRoot() {
    nested = max(0, nested - 1)
    depth = max(0, depth - 1)
  }

  /// `AppFeature.body` sees the send the root just logged; pass it through.
  static func enter(_ description: String) -> Bool {
    depth += 1
    return true
  }

  static func exit() { depth = max(0, depth - 1) }

  /// The action description without module or feature prefixes, keeping the
  /// innermost case: `home(sessionDetail(presented(.pollingPauseChanged(true))))`.
  static func compact(_ description: String) -> String {
    var text = description
    for prefix in ["OpenCode.", "ComposableArchitecture."] {
      text = text.replacingOccurrences(of: prefix, with: "")
    }
    while let start = text.range(of: "PresentationAction<"),
          let end = text.range(of: ">.", range: start.upperBound..<text.endIndex) {
      text.removeSubrange(start.lowerBound..<end.upperBound)
    }
    for prefix in ["HomeFeature.Action.", "SessionFeature.Action.", "VoiceFeature.Action.", "TraceUploadsFeature.Action."] {
      text = text.replacingOccurrences(of: prefix, with: "")
    }
    guard text.count > 150 else { return text }
    return String(text.prefix(70)) + "…" + String(text.suffix(70))
  }

  static func report(_ body: String) {
    guard !reported else { return }
    reported = true
    let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
    let detail = "build \(build) — \(body)"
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
