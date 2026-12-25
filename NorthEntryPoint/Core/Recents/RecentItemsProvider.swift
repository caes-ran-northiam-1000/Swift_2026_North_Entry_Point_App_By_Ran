import AppKit

/// Recent documents known to AppKit. Files opened from the card are noted
/// automatically by AppActions.open, so this list grows with use.
enum RecentItemsProvider {
    static func recentDocuments(limit: Int) -> [URL] {
        Array(NSDocumentController.shared.recentDocumentURLs.prefix(limit))
    }
}
