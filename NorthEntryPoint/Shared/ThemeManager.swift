import SwiftUI
import AppKit

@MainActor
final class ThemeManager: ObservableObject {
    @Published var currentTheme: Constants.Theme = .light {
        didSet {
            saveTheme()
            applyTheme()
        }
    }

    private init() {
        loadTheme()
    }

    static let shared = ThemeManager()

    private func loadTheme() {
        if let rawValue = UserDefaults.standard.string(forKey: Constants.DefaultsKey.appTheme),
           let theme = Constants.Theme(rawValue: rawValue) {
            currentTheme = theme
        } else {
            currentTheme = .light
        }
        applyTheme()
    }

    private func saveTheme() {
        UserDefaults.standard.set(currentTheme.rawValue, forKey: Constants.DefaultsKey.appTheme)
    }

    private func applyTheme() {
        switch currentTheme {
        case .light:
            NSApp.appearance = .init(named: .aqua)
        case .dark:
            NSApp.appearance = .init(named: .darkAqua)
        case .system:
            NSApp.appearance = nil
        }
    }

    var backgroundColor: Color {
        switch currentTheme {
        case .light: return Color.white
        case .dark: return Color(red: 0.12, green: 0.12, blue: 0.14)
        case .system: return Color.primary.opacity(0.05)
        }
    }

    var headerBackgroundColor: Color {
        switch currentTheme {
        case .light: return Color(red: 0.88, green: 0.88, blue: 0.90)
        case .dark: return Color(red: 0.18, green: 0.18, blue: 0.20)
        case .system: return Color.primary.opacity(0.08)
        }
    }

    var searchBackgroundColor: Color {
        switch currentTheme {
        case .light: return Color.primary.opacity(0.06)
        case .dark: return Color.primary.opacity(0.15)
        case .system: return Color.primary.opacity(0.08)
        }
    }

    var dividerColor: Color {
        switch currentTheme {
        case .light: return Color.gray.opacity(0.3)
        case .dark: return Color.gray.opacity(0.2)
        case .system: return Color.gray.opacity(0.25)
        }
    }

    var textColor: Color {
        switch currentTheme {
        case .light: return .primary
        case .dark: return .white
        case .system: return .primary
        }
    }

    var secondaryTextColor: Color {
        switch currentTheme {
        case .light: return .secondary
        case .dark: return Color(white: 0.7)
        case .system: return .secondary
        }
    }

    var itemBackgroundColor: Color {
        switch currentTheme {
        case .light: return Color.primary.opacity(0.04)
        case .dark: return Color.primary.opacity(0.12)
        case .system: return Color.primary.opacity(0.06)
        }
    }

    var itemSelectedBackgroundColor: Color {
        switch currentTheme {
        case .light: return Color.accentColor.opacity(0.25)
        case .dark: return Color.accentColor.opacity(0.4)
        case .system: return Color.accentColor.opacity(0.3)
        }
    }
}
