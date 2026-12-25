import AppKit
import SwiftUI

struct RecentsSectionView: View {
    @ObservedObject var viewModel: CardViewModel

    var body: some View {
        let recents = viewModel.recents

        VStack(alignment: .leading, spacing: 4) {
            SectionHeader(title: "Recent", count: viewModel.recents.count)

            if recents.isEmpty {
                Text("Nothing recent yet")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }

            ForEach(recents, id: \.self) { url in
                row(for: url)
            }
        }
    }

    private func row(for url: URL) -> some View {
        let selected = viewModel.isSelected(.recent(url))

        return HStack(spacing: 10) {
            IconView(image: IconCache.icon(for: url), size: 24)
            Text(url.displayName)
                .lineLimit(1)
            Spacer()
            Text(url.deletingLastPathComponent().lastPathComponent)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            selected ? Color.accentColor.opacity(0.25) : Color.clear,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .overlay(alignment: .leading) {
            if selected {
                Rectangle()
                    .fill(Color.accentColor)
                    .frame(width: 3)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 1) {
            // Single click: select only
            if let index = viewModel.items.firstIndex(of: .recent(url)) {
                viewModel.select(at: index)
            }
        }
        .onTapGesture(count: 2) {
            // Double click: activate
            viewModel.activate(.recent(url))
        }
        .id(CardItem.recent(url))
        .contextMenu {
            Button("Open") { viewModel.activate(.recent(url)) }
            Button("Show in Finder") { AppActions.reveal(url) }
            Button("Pin to Card") { viewModel.pin([url]) }
            Button("Copy Path") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(url.path, forType: .string)
            }
        }
    }
}
