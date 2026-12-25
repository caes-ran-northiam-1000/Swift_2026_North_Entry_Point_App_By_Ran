import AppKit

/// A running, user-facing application.
struct RunningApp: Identifiable, Hashable {
    let app: NSRunningApplication

    var id: pid_t { app.processIdentifier }
    var name: String { app.localizedName ?? "Unknown App" }
    var bundleURL: URL? { app.bundleURL }
    var icon: NSImage? { app.icon }
    var isActive: Bool { app.isActive }

    static func == (lhs: RunningApp, rhs: RunningApp) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// Keeps the list of running apps live using NSWorkspace notifications.
final class RunningAppsMonitor: ObservableObject {
    @Published private(set) var apps: [RunningApp] = []

    private let center = NSWorkspace.shared.notificationCenter
    private var observers: [NSObjectProtocol] = []

    init() {
        refresh()
        let names: [NSNotification.Name] = [
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
            NSWorkspace.didActivateApplicationNotification,
            NSWorkspace.didHideApplicationNotification,
            NSWorkspace.didUnhideApplicationNotification
        ]
        observers = names.map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.refresh()
            }
        }
    }

    deinit {
        observers.forEach { center.removeObserver($0) }
    }

    func refresh() {
        apps = NSWorkspace.shared.runningApplications
            .filter { $0.isUserFacing }
            .map { RunningApp(app: $0) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
