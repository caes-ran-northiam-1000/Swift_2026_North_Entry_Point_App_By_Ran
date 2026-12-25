import AppKit
import SwiftUI

struct PinnedItemView: View {
    let item: PinnedItem
    @ObservedObject var viewModel: CardViewModel
    @StateObject private var themeManager = ThemeManager.shared
    @State private var showCopyFeedback = false

    var body: some View {
        let selected = viewModel.isSelected(.pinned(item.id))
        let isFolder = item.url.isDirectory

        VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                IconView(image: IconCache.icon(for: item.url), size: 44)
                if viewModel.isRunning(item) {
                    RunningDot()
                        .offset(x: 2, y: 2)
                }
            }
            Text(item.name)
                .font(.caption)
                .foregroundStyle(themeManager.textColor)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .frame(maxWidth: .infinity, minHeight: 84)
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
            if let index = viewModel.items.firstIndex(of: .pinned(item.id)) {
                viewModel.select(at: index)
            }
        }
        .onTapGesture(count: 2) {
            // Double click: activate
            viewModel.activate(.pinned(item.id))
        }
        .id(CardItem.pinned(item.id))
        .help(item.url.path)
        .contextMenu {
            Button("Open") { viewModel.activate(.pinned(item.id)) }
            Button("Show in Finder") { AppActions.reveal(item.url) }
            if isFolder {
                Divider()
                Button("Open in Terminal") {
                    openInTerminal()
                }
                Button("Copy Path") {
                    copyPathToClipboard()
                }
            }
            Divider()
            Button("Remove from Card", role: .destructive) { viewModel.unpin(item.id) }
        }
        .overlay(
            Group {
                if showCopyFeedback {
                    Text("Copied!")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green)
                        .cornerRadius(4)
                        .transition(.opacity)
                }
            },
            alignment: .top
        )
    }

    private func copyPathToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.url.path, forType: .string)

        withAnimation(.easeOut(duration: 0.3)) {
            showCopyFeedback = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showCopyFeedback = false
            }
        }
    }

    private func openInTerminal() {
        // Use open command to open folder in Terminal
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["-a", "Terminal", item.url.path]

        do {
            try process.run()
        } catch {
            print("Failed to open in Terminal: \(error)")
        }
    }
}

extension URL {
    var isDirectory: Bool {
        (try? resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
    }
}
