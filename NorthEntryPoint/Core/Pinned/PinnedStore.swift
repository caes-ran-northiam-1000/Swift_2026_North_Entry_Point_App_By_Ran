import Foundation

/// Persists the ordered pinned list as JSON in Application Support.
final class PinnedStore: ObservableObject {
    @Published private(set) var items: [PinnedItem] = []
    private let fileURL: URL

    init(fileURL: URL = PinnedStore.defaultFileURL()) {
        self.fileURL = fileURL
        load()
    }

    static func defaultFileURL() -> URL {
        let base = (try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? FileManager.default.temporaryDirectory
        return base
            .appendingPathComponent("NorthEntryPoint", isDirectory: true)
            .appendingPathComponent("pinned.json")
    }

    /// Adds URLs to the end of the list, skipping any already pinned.
    func pin(_ urls: [URL]) {
        var changed = false
        for url in urls where !items.contains(where: { $0.path == url.path }) {
            items.append(PinnedItem(url: url))
            changed = true
        }
        if changed { save() }
    }

    func remove(_ id: UUID) {
        items.removeAll { $0.id == id }
        save()
    }

    /// Moves `id` so it sits immediately before `target`.
    func move(_ id: UUID, before target: UUID) {
        guard id != target, let from = items.firstIndex(where: { $0.id == id }) else { return }
        var list = items
        let moved = list.remove(at: from)
        guard let to = list.firstIndex(where: { $0.id == target }) else { return }
        list.insert(moved, at: to)
        items = list
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([PinnedItem].self, from: data) else {
            return
        }
        items = decoded
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(items)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            NSLog("NorthEntryPoint: failed to save pinned items: \(error.localizedDescription)")
        }
    }
}
