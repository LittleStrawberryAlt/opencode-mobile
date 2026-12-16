import SwiftUI

nonisolated enum GlassGeometry {
  /// Interactive glass's pressed outline does not clamp oversized radii like
  /// a resting RoundedRectangle path does. Pass it a radius that already fits.
  static func radius(_ radius: CGFloat, height: CGFloat) -> CGFloat {
    min(max(0, radius), max(0, height) / 2)
  }
}

/// Our own stand-ins for the iOS 26-only Liquid Glass types: call sites keep
/// their names and the SDK types stay inside the availability branches, so
/// every signature compiles against the iOS 18 floor.
nonisolated enum OpenCodeGlassStyle: Equatable, Sendable { case regular, clear, identity }
nonisolated enum OpenCodeGlassTransition: Equatable, Sendable { case materialize, matchedGeometry }
nonisolated enum OpenCodeScrollEdgeStyle: Equatable, Sendable { case hard, soft }

extension View {
  /// Liquid Glass, optionally tinted or interactive. The tint is iOS 26+;
  /// below, the closest system material.
  @ViewBuilder
  func openCodeGlass<S: Shape>(in shape: S, interactive: Bool = false, tint: Color? = nil) -> some View {
    if #available(iOS 26.0, *) {
      let glass = tint.map { Glass.regular.tint($0) } ?? .regular
      glassEffect(interactive ? glass.interactive() : glass, in: shape)
    } else {
      openCodeGlassEffect(.regular, in: shape)
    }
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
// iOS 26+ maps our stand-in values onto the real API; iOS 18 falls back to
// the closest system material or no-ops. Never call `glassEffect`,
// `GlassEffectContainer`, `glassEffectID`, `glassEffectUnion`,
// `glassEffectTransition`, `buttonStyle(.glass)`, the scroll edge effect
// modifiers, `safeAreaBar` or `navigationSubtitle` directly, and never hand
// the SDK's glass value, transition or scroll edge style types across a
// signature — the stand-in enums above and the `#available` branches in this
// file are the only places the SDK types may appear, so the iOS 18 floor is
// checkable in one place.

extension View {
  /// Liquid Glass in a shape: the real effect on iOS 26+, the closest system
  /// material below. `.identity` keeps drawing nothing (Reduce Transparency);
  /// interactivity is iOS 26+.
  @ViewBuilder
  func openCodeGlassEffect(_ style: OpenCodeGlassStyle = .regular, in shape: some Shape, interactive: Bool = false) -> some View {
    if #available(iOS 26.0, *) {
      let glass: Glass = switch style {
      case .regular: .regular
      case .clear: .clear
      case .identity: .identity
      }
      glassEffect(interactive ? glass.interactive() : glass, in: shape)
    } else if style == .identity {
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
  func openCodeGlassEffectTransition(_ transition: OpenCodeGlassTransition) -> some View {
    if #available(iOS 26.0, *) {
      let mapped: GlassEffectTransition = switch transition {
      case .materialize: .materialize
      case .matchedGeometry: .matchedGeometry
      }
      glassEffectTransition(mapped)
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
  func openCodeScrollEdgeEffectStyle(_ style: OpenCodeScrollEdgeStyle?, for edges: Edge.Set) -> some View {
    if #available(iOS 26.0, *) {
      let mapped: ScrollEdgeEffectStyle? = switch style {
      case .hard: .hard
      case .soft: .soft
      case nil: nil
      }
      scrollEdgeEffectStyle(mapped, for: edges)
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

  /// A bar beside the safe area that scrolling content runs behind: the
  /// scroll edge bar on iOS 26+, the safe area inset below (the closest
  /// system API; 18 without the edge effect under the bar).
  @ViewBuilder
  func openCodeSafeAreaBar(edge: VerticalEdge, spacing: CGFloat? = nil, @ViewBuilder content: () -> some View) -> some View {
    if #available(iOS 26.0, *) {
      safeAreaBar(edge: edge, spacing: spacing, content: content)
    } else {
      safeAreaInset(edge: edge, spacing: spacing, content: content)
    }
  }

  /// The navigation bar's subtitle on iOS 26+; below, a no-op (the subtitle
  /// didn't exist, and nothing is visually lost).
  @ViewBuilder
  func openCodeNavigationSubtitle(_ subtitle: some StringProtocol) -> some View {
    if #available(iOS 26.0, *) {
      navigationSubtitle(subtitle)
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
