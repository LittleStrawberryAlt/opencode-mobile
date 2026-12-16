import UIKit

// iOS 18 compatibility for UIKit's scroll-edge APIs: the edge effects and
// the container interaction are iOS 26+; below, every setup is a no-op and
// reads report the no-effect defaults. Only this file may name them, so the
// iOS 18 floor is checkable in one place.

extension UIScrollView {
  /// Hides the top edge effect on iOS 26+; below, a no-op (there is none).
  func openCodeSetTopEdgeEffectHidden(_ hidden: Bool) {
    if #available(iOS 26.0, *) {
      topEdgeEffect.isHidden = hidden
    }
  }

  /// Styles the top edge effect: hard when `hard`, otherwise soft. Below 26,
  /// a no-op.
  func openCodeSetTopEdgeEffectStyle(hard: Bool) {
    if #available(iOS 26.0, *) {
      topEdgeEffect.style = hard ? .hard : .soft
    }
  }

  /// Hides the bottom edge effect on iOS 26+; below, a no-op.
  func openCodeSetBottomEdgeEffectHidden(_ hidden: Bool) {
    if #available(iOS 26.0, *) {
      bottomEdgeEffect.isHidden = hidden
    }
  }

  /// Styles the bottom edge effect: hard when `hard`, otherwise soft. Below
  /// 26, a no-op.
  func openCodeSetBottomEdgeEffectStyle(hard: Bool) {
    if #available(iOS 26.0, *) {
      bottomEdgeEffect.style = hard ? .hard : .soft
    }
  }

  /// Whether the top edge effect is hidden: below 26 there is none, so yes.
  var openCodeTopEdgeEffectHidden: Bool {
    guard #available(iOS 26.0, *) else { return true }
    return topEdgeEffect.isHidden
  }

  /// Whether the bottom edge effect is hidden: below 26 there is none, so yes.
  var openCodeBottomEdgeEffectHidden: Bool {
    guard #available(iOS 26.0, *) else { return true }
    return bottomEdgeEffect.isHidden
  }

  /// The top edge effect's style as the lab traces print it: its description
  /// (`hard`/`soft`) on iOS 26+, or `none` below (there is no edge effect).
  var openCodeTopEdgeEffectStyleName: String {
    guard #available(iOS 26.0, *) else { return "none" }
    return String(describing: topEdgeEffect.style)
  }
}

/// What a controller does with a scroll-edge container interaction: the
/// interaction is iOS 26+; below, every setup is a no-op.
protocol ScrollEdgeInteractionHosting {
  /// Adds the interaction to `container`.
  func addTo(_ container: UIView)
  /// Moves the interaction to `scrollView`, reporting whether it moved.
  func connect(to scrollView: UIScrollView?) -> Bool
  /// Whether the interaction is connected to a scroll view.
  var isConnected: Bool { get }
}

/// The live interaction, iOS 26+.
@available(iOS 26.0, *)
private final class LiveScrollEdgeInteraction: ScrollEdgeInteractionHosting {
  private let interaction = UIScrollEdgeElementContainerInteraction()

  init(edge: UIRectEdge, scrollView: UIScrollView?) {
    interaction.edge = edge
    interaction.scrollView = scrollView
  }

  func addTo(_ container: UIView) {
    container.addInteraction(interaction)
  }

  func connect(to scrollView: UIScrollView?) -> Bool {
    guard interaction.scrollView !== scrollView else { return false }
    interaction.scrollView = scrollView
    return true
  }

  var isConnected: Bool { interaction.scrollView != nil }
}

/// The scroll-edge container interaction for `scrollView`, iOS 26+; nil
/// below (there is no edge effect to follow).
func openCodeScrollEdgeInteraction(edge: UIRectEdge, scrollView: UIScrollView?) -> (any ScrollEdgeInteractionHosting)? {
  if #available(iOS 26.0, *) {
    return LiveScrollEdgeInteraction(edge: edge, scrollView: scrollView)
  }
  return nil
}
