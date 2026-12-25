import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private(set) static weak var shared: AppDelegate?

    private var cardController: CardWindowController?
    private var viewModel: CardViewModel?
    private var workspaceManager: WorkspaceManager?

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
    }
}
