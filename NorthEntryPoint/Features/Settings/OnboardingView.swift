import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Welcome to NorthEntryPoint")
                .font(.title2.weight(.semibold))

            Label("Press your shortcut (⌥Space by default) to show or hide the card.", systemImage: "keyboard")
            Label("Drag files, folders, or apps onto the card to pin them.", systemImage: "square.and.arrow.down")
            Label("Window switching is optional. It needs Accessibility permission, which you can enable later in Settings.", systemImage: "hand.raised")

            HStack {
                Spacer()
                Button("Get Started", action: onFinish)
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(maxWidth: 420)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(radius: 20)
        .padding(20)
    }
}
