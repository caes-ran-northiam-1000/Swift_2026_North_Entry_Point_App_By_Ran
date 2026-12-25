import AppKit

extension NSRunningApplication {
    /// Regular apps only. Hides background agents, helpers, and this launcher itself.
    var isUserFacing: Bool {
        activationPolicy == .regular
            && !isTerminated
            && bundleIdentifier != Bundle.main.bundleIdentifier
    }
}
