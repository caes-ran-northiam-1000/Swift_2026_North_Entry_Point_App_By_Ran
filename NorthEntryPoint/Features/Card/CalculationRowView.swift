import SwiftUI

/// Shown at the top of the card when the query is a calculation. Return copies the result.
struct CalculationRowView: View {
    let result: String
    @ObservedObject var viewModel: CardViewModel
    @StateObject private var themeManager = ThemeManager.shared

    var body: some View {
        let selected = viewModel.isSelected(.calculation(result))

        HStack(spacing: 10) {
            Image(systemName: "equal.circle.fill")
                .font(.title3)
                .foregroundStyle(Color.accentColor)
            Text(result)
                .font(.title2.weight(.semibold))
                .foregroundStyle(themeManager.textColor)
                .lineLimit(1)
                .textSelection(.enabled)
            Spacer()
            Text("Return to copy")
                .font(.caption)
                .foregroundStyle(themeManager.secondaryTextColor)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(
            selected ? themeManager.itemSelectedBackgroundColor : themeManager.itemBackgroundColor,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(selected ? Color.accentColor : Color.clear, lineWidth: 2)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.activate(.calculation(result))
        }
        .id(CardItem.calculation(result))
    }
}
