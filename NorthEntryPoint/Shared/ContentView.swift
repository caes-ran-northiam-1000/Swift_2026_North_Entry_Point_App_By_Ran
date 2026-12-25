import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CardViewModel(
        pinnedStore: PinnedStore(),
        runningMonitor: RunningAppsMonitor(),
        recentsTracker: RecentAppsTracker()
    )

    var body: some View {
        CardView(viewModel: viewModel)
            .frame(minWidth: 500, minHeight: 400)
    }
}
