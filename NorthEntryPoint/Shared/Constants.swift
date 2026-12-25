import CoreGraphics
import SwiftUI

enum Constants {
    static let cardDefaultSize = CGSize(width: 700, height: 600)
    static let cardMinSize = CGSize(width: 500, height: 400)
    static let cardCornerRadius: CGFloat = 0
    static let gridColumns = 4
    static let recentsLimit = 10
    static let recentAppsLimit = 8

    enum DefaultsKey {
        static let onboardingComplete = "onboardingComplete"
        static let showRecents = "showRecents"
        static let windowSwitching = "enableWindowSwitching"
        static let appTheme = "appTheme"
        static let currentWorkspace = "currentWorkspace"
        static let workspacesData = "workspacesData"
    }

    enum Theme: String, CaseIterable {
        case light
        case dark
        case system

        var localizedDescription: String {
            switch self {
            case .light: return "Light"
            case .dark: return "Dark"
            case .system: return "System"
            }
        }
    }
}
