import SwiftUI

/// A floating, frosted-glass bottom bar — lightweight version: no matchedGeometryEffect
/// (which was causing lag from constant geometry recalculation), just a fast opacity/scale
/// state change per button. Much snappier.
struct LiquidTabBar: View {
    @Binding var selection: AuraSection

    var body: some View {
        HStack(spacing: 4) {
            ForEach(AuraSection.allCases) { section in
                Button {
                    selection = section
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: section.icon)
                            .font(.system(size: 17, weight: selection == section ? .semibold : .regular))
                        Text(section.rawValue)
                            .font(.system(size: 9.5, weight: .medium))
                    }
                    .foregroundStyle(selection == section ? .primary : .secondary)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 14)
                    .background(
                        Capsule()
                            .fill(.primary.opacity(selection == section ? 0.08 : 0))
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().stroke(.white.opacity(0.4), lineWidth: 1))
        )
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        .animation(.easeOut(duration: 0.15), value: selection)
    }
}
