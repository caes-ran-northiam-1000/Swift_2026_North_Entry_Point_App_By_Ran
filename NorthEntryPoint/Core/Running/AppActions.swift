import AppKit

/// Single place for every action taken on an app or file.
enum AppActions {
    static func activate(_ app: NSRunningApplication) {
        if app.isHidden { _ = app.unhide() }
        _ = app.activate()
    }

    static func hide(_ app: NSRunningApplication) {
        _ = app.hide()
    }

    static func quit(_ app: NSRunningApplication) {
        _ = app.terminate()
    }

    static func forceQuit(_ app: NSRunningApplication) {
        _ = app.forceTerminate()
    }

    static func open(_ url: URL) {
        if !url.isApplicationBundle {
            NSDocumentController.shared.noteNewRecentDocumentURL(url)
        }
        _ = NSWorkspace.shared.open(url)
    }

    static func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}
