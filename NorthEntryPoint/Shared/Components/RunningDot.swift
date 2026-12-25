import SwiftUI

struct RunningDot: View {
    var body: some View {
        Circle()
            .fill(Color.green)
            .frame(width: 6, height: 6)
            .accessibilityLabel("Running")
    }
}
