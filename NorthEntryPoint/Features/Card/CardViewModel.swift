import AppKit
import Combine

/// Everything the card can select, in display order.
enum CardItem: Hashable {
    case pinned(UUID)
    case running(pid_t)
    case window(String)
    case recent(URL)
    case calculation(String)
}

@MainActor
final class CardViewModel: ObservableObject {
    @Published var query: String = "" {
        didSet { selectedIndex = 0 }
    }
    @Published private(set) var selectedIndex: Int = 0
    @Published private(set) var documentRecents: [URL] = []
    @Published private(set) var windowsByPID: [pid_t: [WindowInfo]] = [:]
    @Published private(set) var focusRequest = UUID()
    @Published var showOnboarding = false

    var onRequestDismiss: (() -> Void)?

    let pinnedStore: PinnedStore
    let runningMonitor: RunningAppsMonitor
    let recentsTracker: RecentAppsTracker
    let workspaceManager: WorkspaceManager
    private var cancellables = Set<AnyCancellable>()

    init(pinnedStore: PinnedStore, runningMonitor: RunningAppsMonitor, recentsTracker: RecentAppsTracker, workspaceManager: WorkspaceManager = WorkspaceManager()) {
        self.pinnedStore = pinnedStore
        self.runningMonitor = runningMonitor
        self.recentsTracker = recentsTracker
        self.workspaceManager = workspaceManager

        pinnedStore.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        runningMonitor.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        recentsTracker.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        runningMonitor.$apps
            .dropFirst()
            .sink { [weak self] _ in self?.refreshWindows() }
            .store(in: &cancellables)
        workspaceManager.$currentWorkspaceID
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    // MARK: Settings

    var windowSwitchingEnabled: Bool {
        UserDefaults.standard.bool(forKey: Constants.DefaultsKey.windowSwitching)
    }

    var showRecents: Bool {
        UserDefaults.standard.object(forKey: Constants.DefaultsKey.showRecents) as? Bool ?? true
    }

    // MARK: Filtered sections

    var pinned: [PinnedItem] {
        guard let currentWorkspace = workspaceManager.currentWorkspace else {
            return []
        }
        let currentWorkspaceIDs = Set(currentWorkspace.pinnedItemIDs)
        return pinnedStore.items
            .filter { currentWorkspaceIDs.contains($0.id) }
            .filter { FuzzyMatcher.matches(query, $0.name) }
    }

    var running: [RunningApp] {
        runningMonitor.apps.filter { app in
            FuzzyMatcher.matches(query, app.name)
                || windows(for: app.id).contains { FuzzyMatcher.matches(query, $0.title) }
        }
    }

    var recents: [URL] {
        let pinnedPaths = Set(pinnedStore.items.map(\.path))
        let runningPaths = Set(runningMonitor.apps.compactMap { $0.bundleURL?.path })
        var seen = Set<String>()
        var result: [URL] = []

        for url in recentsTracker.urls + documentRecents {
            let path = url.path
            guard !pinnedPaths.contains(path),
                  !runningPaths.contains(path),
                  !seen.contains(path),
                  FuzzyMatcher.matches(query, url.displayName) else { continue }
            seen.insert(path)
            result.append(url)
        }
        return Array(result.prefix(Constants.recentsLimit))
    }

    func windows(for pid: pid_t) -> [WindowInfo] {
        windowsByPID[pid] ?? []
    }

    func visibleWindows(for app: RunningApp) -> [WindowInfo] {
        let all = windows(for: app.id)
        if query.isEmpty || FuzzyMatcher.matches(query, app.name) {
            return all
        }
        return all.filter { FuzzyMatcher.matches(query, $0.title) }
    }

    /// Flat, ordered list used for keyboard navigation.
    var items: [CardItem] {
        var list: [CardItem] = []
        if let calculation {
            list.append(.calculation(calculation))
        }
        list += pinned.map { .pinned($0.id) }
        for app in running {
            list.append(.running(app.id))
            list += visibleWindows(for: app).map { .window($0.id) }
        }
        if showRecents {
            list += recents.map { .recent($0) }
        }
        return list
    }

    var selectedItem: CardItem? {
        let list = items
        guard list.indices.contains(selectedIndex) else { return nil }
        return list[selectedIndex]
    }

    func isSelected(_ item: CardItem) -> Bool {
        selectedItem == item
    }

    // MARK: Navigation

    func select(at index: Int) {
        guard items.indices.contains(index) else { return }
        selectedIndex = index
    }

    func move(by delta: Int) {
        let count = items.count
        guard count > 0 else { return }
        selectedIndex = min(max(selectedIndex + delta, 0), count - 1)
    }

    func activateSelected() {
        guard let item = selectedItem else { return }
        activate(item)
    }

    func activate(_ item: CardItem) {
        switch item {
        case .pinned(let id):
            guard let pin = pinnedStore.items.first(where: { $0.id == id }) else { return }
            if pin.url.isApplicationBundle, let app = runningApp(forBundleURL: pin.url) {
                AppActions.activate(app.app)
            } else {
                AppActions.open(pin.url)
            }
        case .running(let pid):
            if let app = runningMonitor.apps.first(where: { $0.id == pid }) {
                AppActions.activate(app.app)
            }
        case .window(let id):
            if let window = allWindows.first(where: { $0.id == id }) {
                WindowListService.raise(window)
            }
        case .calculation(let result):
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(result, forType: .string)
        case .recent(let url):
            AppActions.open(url)
        }
        onRequestDismiss?()
    }

    // MARK: Actions on running apps

    func quit(_ app: RunningApp) { AppActions.quit(app.app) }
    func forceQuit(_ app: RunningApp) { AppActions.forceQuit(app.app) }
    func hide(_ app: RunningApp) { AppActions.hide(app.app) }

    func runningApp(forBundleURL url: URL) -> RunningApp? {
        runningMonitor.apps.first { $0.bundleURL?.path == url.path }
    }

    func isRunning(_ pin: PinnedItem) -> Bool {
        pin.url.isApplicationBundle && runningApp(forBundleURL: pin.url) != nil
    }

    // MARK: Pinned actions

    func pin(_ urls: [URL]) {
        let ids = pinnedStore.pin(urls)
        guard let currentWorkspace = workspaceManager.currentWorkspace else { return }
        for id in ids {
            workspaceManager.addPinnedItemID(id, to: currentWorkspace)
        }
    }

    func unpin(_ id: UUID) {
        pinnedStore.remove(id)
        // Remove from all workspaces
        for workspace in workspaceManager.workspaces {
            workspaceManager.removePinnedItemID(id, from: workspace)
        }
    }

    func movePinned(_ id: UUID, before target: UUID) { pinnedStore.move(id, before: target) }

    // MARK: Calculator

    /// The result of the current query when it is a calculation, otherwise nil.
    var calculation: String? {
        Calculator.evaluate(query)
    }

    // MARK: Workspace switching and transfer

    /// Switches to the workspace at a zero-based position. Driven by ⌘1 to ⌘9.
    func switchWorkspace(at index: Int) {
        let workspaces = workspaceManager.workspaces
        guard workspaces.indices.contains(index) else { return }
        workspaceManager.switchToWorkspace(workspaces[index])
        selectedIndex = 0
    }

    /// Adds the snapshot's workspaces. A workspace with the same name is merged into the
    /// existing one, and paths that no longer exist on this Mac are skipped.
    func importWorkspaces(_ export: WorkspaceExport) {
        for snapshot in export.workspaces where !snapshot.name.trimmingCharacters(in: .whitespaces).isEmpty {
            let target: Workspace
            if let existing = workspaceManager.workspaces.first(where: { $0.name == snapshot.name }) {
                target = existing
            } else {
                workspaceManager.createWorkspace(name: snapshot.name)
                guard let created = workspaceManager.workspaces.last else { continue }
                target = created
            }
            let urls = snapshot.paths
                .map { URL(fileURLWithPath: $0) }
                .filter { FileManager.default.fileExists(atPath: $0.path) }
            for id in pinnedStore.pin(urls) {
                workspaceManager.addPinnedItemID(id, to: target)
            }
        }
    }

    // MARK: Lifecycle

    func refreshAll() {
        query = ""
        selectedIndex = 0
        runningMonitor.refresh()
        documentRecents = RecentItemsProvider.recentDocuments(limit: Constants.recentsLimit)
        refreshWindows()
        focusRequest = UUID()
    }

    func refreshWindows() {
        guard windowSwitchingEnabled, AccessibilityService.isTrusted else {
            windowsByPID = [:]
            return
        }
        var map: [pid_t: [WindowInfo]] = [:]
        for app in runningMonitor.apps {
            map[app.id] = WindowListService.windows(for: app.id)
        }
        windowsByPID = map
    }

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: Constants.DefaultsKey.onboardingComplete)
        showOnboarding = false
    }

    private var allWindows: [WindowInfo] {
        windowsByPID.values.flatMap { $0 }
    }
}
