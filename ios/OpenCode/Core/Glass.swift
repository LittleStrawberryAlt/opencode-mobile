import SwiftUI

nonisolated enum GlassGeometry {
  /// Interactive glass's pressed outline does not clamp oversized radii like
  /// a resting RoundedRectangle path does. Pass it a radius that already fits.
  static func radius(_ radius: CGFloat, height: CGFloat) -> CGFloat {
    min(max(0, radius), max(0, height) / 2)
  }
}

extension View {
  /// Liquid Glass, optionally tinted or interactive.
  func openCodeGlass<S: Shape>(in shape: S, interactive: Bool = false, tint: Color? = nil) -> some View {
    let glass = tint.map { Glass.regular.tint($0) } ?? .regular
    return openCodeGlassEffect(interactive ? glass.interactive() : glass, in: shape)
  }

  /// Native prominent glass. Keeping this here prevents custom blue rectangles
  /// from drifting away from the platform's interaction and accessibility states.
  func openCodePrimaryButton() -> some View {
    openCodeGlassProminentButton()
      .controlSize(.large)
  }

  /// Neutral companion to the primary action.
  func openCodeSecondaryButton() -> some View {
    openCodeGlassButton()
      .controlSize(.large)
  }
}

// MARK: - iOS 18 compatibility
//
// The app builds against the iOS 26 SDK but runs back to iOS 18.0, so every
// iOS 26-only Liquid Glass API is called through one of the helpers below:
// iOS 26+ forwards to the real API; iOS 18 falls back to the closest system
// material or no-ops. Never call `glassEffect`, `GlassEffectContainer`,
// `glassEffectID`, `glassEffectUnion`, `glassEffectTransition`,
// `buttonStyle(.glass)` or the scroll edge effect modifiers directly — only
// this file may, so the iOS 18 floor is checkable in one place.

extension View {
  /// Liquid Glass in a shape: the real effect on iOS 26+, the closest system
  /// material below. `.identity` keeps drawing nothing (Reduce Transparency).
  @ViewBuilder
  func openCodeGlassEffect(_ glass: Glass = .regular, in shape: some Shape) -> some View {
    if #available(iOS 26.0, *) {
      glassEffect(glass, in: shape)
    } else if glass == .identity {
      self
    } else {
      background(.ultraThinMaterial, in: shape)
    }
  }

  /// A stable identity for one glass shape, so shapes morph into each other.
  /// Morphing is iOS 26+; below, a no-op.
  @ViewBuilder
  func openCodeGlassEffectID(_ id: (some Hashable & Sendable)?, in namespace: Namespace.ID) -> some View {
    if #available(iOS 26.0, *) {
      glassEffectID(id, in: namespace)
    } else {
      self
    }
  }

  /// Fuses glass shapes into one. iOS 26+; below, a no-op.
  @ViewBuilder
  func openCodeGlassEffectUnion(id: (some Hashable & Sendable)?, namespace: Namespace.ID) -> some View {
    if #available(iOS 26.0, *) {
      glassEffectUnion(id: id, namespace: namespace)
    } else {
      self
    }
  }

  /// How a glass shape appears and leaves. iOS 26+; below, a no-op.
  @ViewBuilder
  func openCodeGlassEffectTransition(_ transition: GlassEffectTransition) -> some View {
    if #available(iOS 26.0, *) {
      glassEffectTransition(transition)
    } else {
      self
    }
  }

  /// Native glass buttons: `.glass` on iOS 26+, the bordered capsule below so
  /// the pill look survives.
  @ViewBuilder
  func openCodeGlassButton() -> some View {
    if #available(iOS 26.0, *) {
      buttonStyle(.glass)
    } else {
      buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
    }
  }

  /// Native prominent glass buttons.
  @ViewBuilder
  func openCodeGlassProminentButton() -> some View {
    if #available(iOS 26.0, *) {
      buttonStyle(.glassProminent)
    } else {
      buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
    }
  }

  /// Scroll edge effects: `.hard`, `.soft` or nil on iOS 26+; below, a no-op.
  @ViewBuilder
  func openCodeScrollEdgeEffectStyle(_ style: ScrollEdgeEffectStyle?, for edges: Edge.Set) -> some View {
    if #available(iOS 26.0, *) {
      scrollEdgeEffectStyle(style, for: edges)
    } else {
      self
    }
  }

  /// Removes scroll edge effects on iOS 26+; below, a no-op.
  @ViewBuilder
  func openCodeScrollEdgeEffectHidden(_ hidden: Bool, for edges: Edge.Set) -> some View {
    if #available(iOS 26.0, *) {
      scrollEdgeEffectHidden(hidden, for: edges)
    } else {
      self
    }
  }
}

/// One morphing glass group: the Liquid Glass shapes inside it blend and morph
/// into each other on iOS 26+. Below, the contents composite as one layer.
struct OpenCodeGlassContainer<Content: View>: View {
  private let spacing: CGFloat?
  private let content: Content

  init(spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
    self.spacing = spacing
    self.content = content()
  }

  var body: some View {
    if #available(iOS 26.0, *) {
      GlassEffectContainer(spacing: spacing) {
        content
      }
    } else {
      content
        .compositingGroup()
    }
  }
}
