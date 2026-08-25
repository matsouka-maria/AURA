import SwiftUI

/// "Clean girl" design system: warm off-white surfaces, whisper-thin borders,
/// soft diffuse shadows, color used sparingly as accent — never big flat washes.
enum AuraTheme {
    static let cornerRadius: CGFloat = 20
    static let cardPadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 36
    static let itemSpacing: CGFloat = 10

    static var cardShadow: Color { Color.black.opacity(0.04) }
    static var hairline: Color { Color.primary.opacity(0.06) }

    /// Warm, creamy background — not stark white, not gray.
    static var canvasBackground: Color {
        #if os(macOS)
        Color(nsColor: .textBackgroundColor).opacity(0.4)
        #else
        Color(uiColor: .systemGroupedBackground)
        #endif
    }

    /// Elegant serif for page titles — the "clean girl" editorial touch.
    static func displayFont(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

/// A whisper-quiet card: white/near-white surface, hairline border, soft shadow.
/// Color is used only as a tiny accent (small dot/bar), never a big tinted fill —
/// that's what keeps it feeling clean instead of "kids app pastel."
struct NotionCard: ViewModifier {
    var tint: Color = .clear
    var padding: CGFloat = AuraTheme.cardPadding

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                    .fill(.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                    .stroke(AuraTheme.hairline, lineWidth: 1)
            )
            .shadow(color: AuraTheme.cardShadow, radius: 12, y: 4)
    }
}

extension View {
    func notionCard(tint: Color = .clear, padding: CGFloat = AuraTheme.cardPadding) -> some View {
        modifier(NotionCard(tint: tint, padding: padding))
    }

    /// Subtle lift-on-hover for macOS, no-op on iOS — used on interactive cards/buttons.
    func hoverLift() -> some View {
        #if os(macOS)
        self.modifier(HoverLiftModifier())
        #else
        self
        #endif
    }
}

#if os(macOS)
private struct HoverLiftModifier: ViewModifier {
    @State private var hovering = false
    func body(content: Content) -> some View {
        content
            .scaleEffect(hovering ? 1.01 : 1.0)
            .animation(.easeOut(duration: 0.12), value: hovering)
            .onHover { hovering = $0 }
    }
}
#endif
