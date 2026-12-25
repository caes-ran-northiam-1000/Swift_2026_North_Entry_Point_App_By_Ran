import SwiftUI

/// The card surface: a rectangular background with square corners.
struct SquircleBackground<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ThemeManager.shared.backgroundColor)
            .overlay(
                Rectangle()
                    .stroke(ThemeManager.shared.dividerColor, lineWidth: 1)
            )
    }
}
