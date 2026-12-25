import AppKit
import SwiftUI

struct RunningAppRowView: View {
    let app: RunningApp
    @ObservedObject var viewModel: CardViewModel

    var body: some View {
        let selected = viewModel.isSelected(.running(app.id))

        HStack(spacing: 10) {
            IconView(image: app.icon ?? NSImage(), size: 28)
            Text(app.name)
                .foregroundStyle(ThemeManager.shared.textColor)
                .lineLimit(1)
            RunningDot()
            Spacer()
            Button {
                viewModel.quit(app)
            } label: {
                Image(systemName: "xmark.circle.fill")
            }
            .buttonStyle(.plain)
            .foregroundStyle(ThemeManager.shared.secondaryTextColor)
            .help("Quit \(app.name)")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            selected ? ThemeManager.shared.itemSelectedBackgroundColor : Color.clear,
            in: Rectangle()
        )
        .overlay(
            Rectangle()
                .stroke(selected ? Color.accentColor : Color.clear, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture(count: 1) {
            // Single click: select only
            if let index = viewModel.items.firstIndex(of: .running(app.id)) {
                viewModel.select(at: index)
            }
        }
        .onTapGesture(count: 2) {
            // Double click: activate
            viewModel.activate(.running(app.id))
        }
        .id(CardItem.running(app.id))
        .contextMenu {
            if let url = app.bundleURL {
                Button("Show in Finder") { AppActions.reveal(url) }
                Button("Pin to Card") { viewModel.pin([url]) }
            }
            Button("Hide") { viewModel.hide(app) }
            Button("Quit") { viewModel.quit(app) }
            Button("Force Quit", role: .destructive) { viewModel.forceQuit(app) }
        }
    }
}

/// An individual window beneath its app. Only shown when window switching is enabled.
struct WindowRowView: View {
    let window: WindowInfo
    @ObservedObject var viewModel: CardViewModel

    var body: some View {
        let selected = viewModel.isSelected(.window(window.id))

        HStack(spacing: 8) {
            Image(systemName: "macwindow")
                .foregroundStyle(ThemeManager.shared.secondaryTextColor)
            Text(window.title)
                .font(.callout)
                .foregroundStyle(ThemeManager.shared.textColor)
                .lineLimit(1)
        }
        .padding(.leading, 48)
        .padding(.vertical, 3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            selected ? ThemeManager.shared.itemSelectedBackgroundColor : Color.clear,
            in: Rectangle()
        )
        .overlay(
            Rectangle()
                .stroke(selected ? Color.accentColor : Color.clear, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture(count: 1) {
            // Single click: select only
            if let index = viewModel.items.firstIndex(of: .window(window.id)) {
                viewModel.select(at: index)
            }
        }
        .onTapGesture(count: 2) {
            // Double click: activate
            viewModel.activate(.window(window.id))
        }
        .id(CardItem.window(window.id))
    }
}
