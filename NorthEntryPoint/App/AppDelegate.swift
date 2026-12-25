import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private(set) static weak var shared: AppDelegate?

    private var cardController: CardWindowController?
    private var viewModel: CardViewModel?
    private var workspaceManager: WorkspaceManager?
    private var statusItem: NSStatusItem?

    override init() {
        super.init()
        AppDelegate.shared = self
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let workspaceManager = WorkspaceManager()
        let model = CardViewModel(
            pinnedStore: PinnedStore(),
            runningMonitor: RunningAppsMonitor(),
            recentsTracker: RecentAppsTracker(),
            workspaceManager: workspaceManager
        )
        let controller = CardWindowController(viewModel: model)

        model.onRequestDismiss = { [weak controller] in controller?.hide() }
        model.showOnboarding = !UserDefaults.standard.bool(forKey: Constants.DefaultsKey.onboardingComplete)

        HotkeyManager.start { [weak controller] in
            controller?.toggle()
        }

        viewModel = model
        cardController = controller
        self.workspaceManager = workspaceManager
        statusItem = makeStatusItem()

        // Show the card on launch since this is now a regular app
        controller.show()
    }

    // MARK: Menu bar item

    /// The app has no Dock icon, so the menu bar item is how people open the card, open Settings, and quit.
    private func makeStatusItem() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(systemSymbolName: "square.grid.2x2", accessibilityDescription: "NorthEntryPoint")

        let menu = NSMenu()
        menu.addItem(menuItem("Show Card", action: #selector(showCard)))
        menu.addItem(menuItem("Settings…", action: #selector(openSettings), key: ","))
        menu.addItem(.separator())
        menu.addItem(menuItem("Quit NorthEntryPoint", action: #selector(quitApp), key: "q"))
        item.menu = menu
        return item
    }

    private func menuItem(_ title: String, action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func showCard() {
        cardController?.show()
    }

    @objc private func openSettings() {
        NSApp.activate()
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
