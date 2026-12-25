import Foundation

/// A pinned file, folder, or application shown on the card.
struct PinnedItem: Identifiable, Codable, Hashable {
    let id: UUID
    let path: String

    init(url: URL) {
        self.id = UUID()
        self.path = url.path
    }

    var url: URL { URL(fileURLWithPath: path) }
    var name: String { url.displayName }

    var bundleIdentifier: String? {
        url.isApplicationBundle ? Bundle(url: url)?.bundleIdentifier : nil
    }
}
