import SwiftUI

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.caption2.weight(.semibold))
            .foregroundStyle(ThemeManager.shared.secondaryTextColor)
            .tracking(0.5)
            .padding(.vertical, 2)
    }
}
