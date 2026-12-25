import AppKit

/// In-memory history of recently activated apps, most recent first.
final class RecentAppsTracker: ObservableObject {
    @Published private(set) var urls: [URL] = []

    private let limit: Int
    private var observer: NSObjectProtocol?

    init(limit: Int = Constants.recentAppsLimit, observe: Bool = true) {
        self.limit = limit
        guard observe else { return }
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.isUserFacing,
                  let url = app.bundleURL else { return }
            self?.record(url)
        }
    }

    deinit {
        if let observer {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }
    }

    func record(_ url: URL) {
        urls.removeAll { $0 == url }
        urls.insert(url, at: 0)
        if urls.count > limit {
            urls = Array(urls.prefix(limit))
        }
    }
}
