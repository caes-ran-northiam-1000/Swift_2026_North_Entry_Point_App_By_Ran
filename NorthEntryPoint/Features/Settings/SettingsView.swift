import KeyboardShortcuts
import SwiftUI

struct SettingsView: View {
    @AppStorage(Constants.DefaultsKey.showRecents) private var showRecents = true
    @AppStorage(Constants.DefaultsKey.windowSwitching) private var windowSwitching = false

    @State private var launchAtLogin = LaunchAtLoginService.isEnabled
    @State private var errorMessage: String?
    @StateObject private var themeManager = ThemeManager.shared

    var body: some View {
        Form {
            Section("Shortcut") {
                KeyboardShortcuts.Recorder("Show card", name: .toggleCard)
            }

            Section("Appearance") {
                Picker("Theme", selection: $themeManager.currentTheme) {
                    ForEach(Constants.Theme.allCases, id: \.self) { theme in
                        Text(theme.localizedDescription).tag(theme)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Behavior") {
                Toggle("Open at login", isOn: Binding(
                    get: { launchAtLogin },
                    set: { newValue in
                        do {
                            try LaunchAtLoginService.setEnabled(newValue)
                            launchAtLogin = newValue
                            errorMessage = nil
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                ))
                Toggle("Show recent items", isOn: $showRecents)
            }

            Section {
                Toggle("List individual windows", isOn: Binding(
                    get: { windowSwitching },
                    set: { enabled in
                        windowSwitching = enabled
                        if enabled && !AccessibilityService.isTrusted {
                            AccessibilityService.requestAccess()
                        }
                    }
                ))
                Text("Shows each window under its app and lets you raise a specific one. Requires Accessibility permission, which NorthEntryPoint uses only to read window titles and raise windows.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Open Accessibility Settings") {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                        _ = NSWorkspace.shared.open(url)
                    }
                }
            } header: {
                Text("Window switching (optional)")
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption)
            }
        }
        .formStyle(.grouped)
        .frame(width: 480)
        .padding()
    }
}
