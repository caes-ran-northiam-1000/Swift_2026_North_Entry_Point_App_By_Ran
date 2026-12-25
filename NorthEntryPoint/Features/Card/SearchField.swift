import SwiftUI

struct SearchField: View {
    @Binding var text: String
    let focusRequest: UUID

    @FocusState private var isFocused: Bool
    @StateObject private var themeManager = ThemeManager.shared

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(themeManager.secondaryTextColor)
                .font(.body)

            TextField("Search apps, folders, files", text: $text)
                .textFieldStyle(.plain)
                .font(.body)
                .foregroundStyle(themeManager.textColor)
                .focused($isFocused)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.body)
                }
                .buttonStyle(.plain)
                .foregroundStyle(themeManager.secondaryTextColor)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(themeManager.searchBackgroundColor, in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isFocused ? Color.accentColor : themeManager.dividerColor, lineWidth: isFocused ? 2 : 1)
        )
        .onAppear { isFocused = true }
        .onChange(of: focusRequest) { _, _ in
            isFocused = true
        }
    }
}
