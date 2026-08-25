import SwiftUI

/// Cross-platform background colors — iOS/macOS use different system color APIs.
enum AuraBackground {
    static var secondary: Color {
        AuraTheme.canvasBackground
    }
}
