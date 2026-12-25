import AppKit
import SwiftUI

/// Borderless floating panel that hosts the card. Dismisses when it loses focus.
final class CardPanel: NSPanel {
    var onResignKey: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func resignKey() {
        super.resignKey()
        onResignKey?()
    }
}

@MainActor
final class CardWindowController {
    private let viewModel: CardViewModel
    private var panel: CardPanel?
    private var keyMonitor: Any?

    init(viewModel: CardViewModel) {
        self.viewModel = viewModel
    }

    var isVisible: Bool {
        panel?.isVisible ?? false
    }

    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }

    func show() {
        let panel = makePanelIfNeeded()
        viewModel.refreshAll()
        position(panel)
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func makePanelIfNeeded() -> CardPanel {
        if let existing = panel {
            return existing
        }

        let newPanel = CardPanel(
            contentRect: NSRect(origin: .zero, size: Constants.cardDefaultSize),
            styleMask: [.borderless, .resizable],
            backing: .buffered,
            defer: false
        )
        newPanel.isFloatingPanel = true
        newPanel.level = .floating
        newPanel.isOpaque = false
        newPanel.backgroundColor = .clear
        newPanel.hasShadow = true
        newPanel.isMovableByWindowBackground = true
        newPanel.hidesOnDeactivate = false
        newPanel.isReleasedWhenClosed = false
        newPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        newPanel.minSize = Constants.cardMinSize

        let host = NSHostingView(rootView: CardView(viewModel: viewModel))
        host.wantsLayer = true
        host.layer?.backgroundColor = NSColor.clear.cgColor
        newPanel.contentView = host

        newPanel.onResignKey = { [weak self] in
            self?.hide()
        }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return MainActor.assumeIsolated { self.handleKey(event) }
        }

        panel = newPanel
        return newPanel
    }

    private func handleKey(_ event: NSEvent) -> NSEvent? {
        guard let panel, event.window === panel,
              let key = NavigationKey(keyCode: event.keyCode) else {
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

    private func position(_ panel: NSPanel) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
            ?? NSScreen.main
            ?? NSScreen.screens[0]
        let area = screen.visibleFrame
        let size = panel.frame.size
        let origin = NSPoint(
            x: area.midX - size.width / 2,
            y: area.midY - size.height / 2 + area.height * 0.08
        )
        panel.setFrameOrigin(origin)
    }
}
