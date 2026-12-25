import AppKit
import ApplicationServices

/// A single window of another app, read through the Accessibility API.
struct WindowInfo: Identifiable {
    let id: String
    let pid: pid_t
    let title: String
    let element: AXUIElement
    var isTab: Bool = false
    var tabGroup: String? = nil
}

/// Browser bundle identifiers
enum BrowserBundle: String, CaseIterable {
    case safari = "com.apple.Safari"
    case chrome = "com.google.Chrome"
    case firefox = "org.mozilla.firefox"
    case edge = "com.microsoft.edgemac"
    case brave = "com.brave.Browser"
    case opera = "com.operasoftware.Opera"
    case vivaldi = "com.vivaldi.Vivaldi"
}

/// Optional feature. Uses Accessibility rather than CGWindowList because
/// window titles from CGWindowList require Screen Recording permission.
enum WindowListService {
    static func isBrowser(pid: pid_t) -> Bool {
        guard let bundleURL = NSRunningApplication(processIdentifier: pid)?.bundleURL,
              let bundle = Bundle(url: bundleURL),
              let bundleID = bundle.bundleIdentifier else {
            return false
        }
        return BrowserBundle.allCases.contains { $0.rawValue == bundleID }
    }

    static func windows(for pid: pid_t) -> [WindowInfo] {
        guard AccessibilityService.isTrusted else { return [] }

        let appElement = AXUIElementCreateApplication(pid)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(appElement, kAXWindowsAttribute as CFString, &value) == .success,
              let elements = value as? [AXUIElement] else {
            return []
        }

        let isBrowserApp = isBrowser(pid: pid)

        return elements.enumerated().compactMap { index, element in
            var titleValue: CFTypeRef?
            _ = AXUIElementCopyAttributeValue(element, kAXTitleAttribute as CFString, &titleValue)
            guard let title = titleValue as? String, !title.isEmpty else { return nil }

            var windowInfo = WindowInfo(id: "\(pid)-\(index)", pid: pid, title: title, element: element)

            // For browsers, try to detect tabs by looking for tab groups or subwindows
            if isBrowserApp {
                windowInfo.isTab = detectTab(element)
                windowInfo.tabGroup = extractTabGroup(title)
            }

            return windowInfo
        }
    }

    private static func detectTab(_ element: AXUIElement) -> Bool {
        // Try to detect if this window is a tab by checking for tab-related attributes
        var roleValue: CFTypeRef?
        _ = AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &roleValue)
        let role = roleValue as? String

        // Check if this is a tab or part of a tab group
        if role == kAXTabGroupRole || role == kAXRadioButtonRole {
            return true
        }

        // For browsers, most windows are tabs, so we'll treat them as such
        // This is a simplified approach since true tab detection is complex
        return false
    }

    private static func extractTabGroup(_ title: String) -> String? {
        // Extract browser name from title to group tabs
        // e.g., "Safari - Wikipedia" -> group under "Safari"
        let browsers = BrowserBundle.allCases.map { $0.rawValue.lowercased() }
        for browser in browsers {
            if title.lowercased().contains(browser.replacingOccurrences(of: ".", with: " ")) {
                return browser
            }
        }
        return nil
    }

    @discardableResult
    static func raise(_ window: WindowInfo) -> Bool {
        guard AXUIElementPerformAction(window.element, kAXRaiseAction as CFString) == .success else {
            return false
        }
        _ = NSRunningApplication(processIdentifier: window.pid)?.activate()
        return true
    }
}
