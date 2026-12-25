import SwiftUI

struct RunningSectionView: View {
    @ObservedObject var viewModel: CardViewModel

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 10),
        count: Constants.gridColumns
    )

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Running", count: viewModel.running.count)

            if viewModel.running.isEmpty {
                Text("No matching apps")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            } else {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(viewModel.running) { app in
                        RunningAppCardView(app: app, viewModel: viewModel)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
}

/// A card-style view for running apps
struct RunningAppCardView: View {
    let app: RunningApp
    @ObservedObject var viewModel: CardViewModel
    @StateObject private var themeManager = ThemeManager.shared

    var body: some View {
        let selected = viewModel.isSelected(.running(app.id))
        let windows = viewModel.visibleWindows(for: app)
        let isBrowser = WindowListService.isBrowser(pid: app.id)

        VStack(spacing: 8) {
            // App icon and name
            VStack(spacing: 6) {
                IconView(image: app.icon ?? NSImage(), size: 44)
                Text(app.name)
                    .font(.caption)
                    .foregroundStyle(themeManager.textColor)
                    .lineLimit(1)
                    .multilineTextAlignment(.center)
            }

            // Window count indicator
            if !windows.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: isBrowser ? "rectangle.on.rectangle" : "macwindow")
                        .font(.caption2)
                        .foregroundStyle(themeManager.secondaryTextColor)
                    Text("\(windows.count)")
                        .font(.caption2)
                        .foregroundStyle(themeManager.secondaryTextColor)
                }
            }

            // Quit button
            Button {
                viewModel.quit(app)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .foregroundStyle(themeManager.secondaryTextColor)
            .help("Quit \(app.name)")
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            selected ? themeManager.itemSelectedBackgroundColor : themeManager.itemBackgroundColor,
            in: Rectangle()
        )
        .overlay(
            Rectangle()
                .stroke(selected ? Color.accentColor : themeManager.dividerColor, lineWidth: selected ? 2 : 1)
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
