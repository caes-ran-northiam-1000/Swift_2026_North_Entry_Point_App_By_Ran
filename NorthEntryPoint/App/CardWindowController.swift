import AppKit
import SwiftUI

/// Standard window with title bar and traffic light buttons
final class CardWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

@MainActor
final class CardWindowController {
    private let viewModel: CardViewModel
    private var window: CardWindow?
    private var keyMonitor: Any?

    init(viewModel: CardViewModel) {
        self.viewModel = viewModel
    }

    var isVisible: Bool {
        window?.isVisible ?? false
    }

    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }

    func show() {
        let window = makeWindowIfNeeded()
        viewModel.refreshAll()
        position(window)
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func hide() {
        window?.orderOut(nil)
    }

    private func makeWindowIfNeeded() -> CardWindow {
        if let existing = window {
            return existing
        }

        let newWindow = CardWindow(
            contentRect: NSRect(origin: .zero, size: Constants.cardDefaultSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        newWindow.title = "NorthEntryPoint"
        newWindow.isReleasedWhenClosed = false
        newWindow.minSize = Constants.cardMinSize
        newWindow.center()

        let host = NSHostingView(rootView: CardView(viewModel: viewModel))
        host.wantsLayer = true
        host.layer?.backgroundColor = NSColor.clear.cgColor
        newWindow.contentView = host

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return MainActor.assumeIsolated { self.handleKey(event) }
        }

        window = newWindow
        return newWindow
    }

    private func handleKey(_ event: NSEvent) -> NSEvent? {
        guard let window, event.window === window else { return event }

        if event.modifierFlags.contains(.command),
           let character = event.charactersIgnoringModifiers,
           let number = Int(character), (1...9).contains(number) {
            viewModel.switchWorkspace(at: number - 1)
            return nil
        }

        guard let key = NavigationKey(keyCode: event.keyCode) else {
            return event
        }

        switch key {
        case .down:
            viewModel.move(by: 1)
        case .up:
            viewModel.move(by: -1)
        case .submit:
            viewModel.activateSelected()
        case .escape:
            if viewModel.query.isEmpty {
                hide()
            } else {
                viewModel.query = ""
            }
        }
        return nil
    }

    private func position(_ window: CardWindow) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
            ?? NSScreen.main
            ?? NSScreen.screens[0]
        let area = screen.visibleFrame
        let size = window.frame.size
        let origin = NSPoint(
            x: area.midX - size.width / 2,
            y: area.midY - size.height / 2 + area.height * 0.08
        )
        window.setFrameOrigin(origin)
    }
}
