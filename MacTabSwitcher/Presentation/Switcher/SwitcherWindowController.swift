//
//  SwitcherWindowController.swift
//  MacTabSwitcher
//

import Cocoa

class SwitcherWindowController: NSWindowController {
    init(viewModel: SwitcherViewModel) {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 140),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovable = false

        super.init(window: panel)

        contentViewController = SwitcherViewController(viewModel: viewModel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showCentered() {
        guard let screen = NSScreen.main, let window = self.window else { return }
        let screenRect = screen.visibleFrame
        let windowSize = window.frame.size
        let x = screenRect.minX + (screenRect.width - windowSize.width) / 2
        let y = screenRect.minY + (screenRect.height - windowSize.height) / 2
        window.setFrameOrigin(NSPoint(x: x, y: y))
        showWindow(nil)
    }
}
