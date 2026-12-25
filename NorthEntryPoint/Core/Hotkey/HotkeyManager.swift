import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let toggleCard = Self("toggleCard", default: .init(.space, modifiers: [.option]))
}

enum HotkeyManager {
    /// Registers the global shortcut. The shortcut is user-rebindable in Settings.
    static func start(action: @escaping () -> Void) {
        KeyboardShortcuts.onKeyDown(for: .toggleCard, action: action)
    }
}
