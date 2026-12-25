import SwiftUI
import UniformTypeIdentifiers

struct PinnedSectionView: View {
    @ObservedObject var viewModel: CardViewModel

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 10),
        count: Constants.gridColumns
    )

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Pinned", count: viewModel.pinned.count)

            if viewModel.pinned.isEmpty {
                Text("Drop files, folders, or apps here to pin them")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4]))
                            .foregroundStyle(.secondary.opacity(0.4))
                    )
            } else {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(viewModel.pinned) { item in
                        PinnedItemView(item: item, viewModel: viewModel)
                            .frame(maxWidth: .infinity)
                            .onDrag {
                                NSItemProvider(object: item.id.uuidString as NSString)
                            }
                            .onDrop(
                                of: [.plainText],
                                delegate: ReorderDropDelegate(target: item.id, viewModel: viewModel)
                            )
                    }
                }
            }
        }
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            Task {
                let urls = await PinnedDropHandler.fileURLs(from: providers)
                viewModel.pin(urls)
            }
            return true
        }
    }
}

/// Handles reordering: a tile dragged onto another tile is placed before it.
struct ReorderDropDelegate: DropDelegate {
    let target: UUID
    let viewModel: CardViewModel

    func validateDrop(info: DropInfo) -> Bool {
        info.hasItemsConforming(to: [.plainText])
    }

    func performDrop(info: DropInfo) -> Bool {
        guard let provider = info.itemProviders(for: [.plainText]).first else { return false }
        let target = target
        let model = viewModel
        provider.loadObject(ofClass: NSString.self) { object, _ in
            guard let string = object as? String, let id = UUID(uuidString: string) else { return }
            DispatchQueue.main.async {
                model.movePinned(id, before: target)
            }
        }
        return true
    }
}
