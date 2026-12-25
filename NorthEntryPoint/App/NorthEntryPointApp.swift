import SwiftUI

@main
struct NorthEntryPointApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        UserDefaults.standard.register(defaults: [
            Constants.DefaultsKey.showRecents: true
        ])
    }

    var body: some Scene {
        // The card is the only UI. Settings is reached from the card's gear button.
        Settings {
            SettingsView()
        }
    }
}
