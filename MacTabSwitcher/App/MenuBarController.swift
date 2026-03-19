//
//  MenuBarController.swift
//  MacTabSwitcher
//

import Cocoa

class MenuBarController {
    private var statusItem: NSStatusItem?

    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "rectangle.on.rectangle", accessibilityDescription: "MacTabSwitcher")
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Quit MacTabSwitcher", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem?.menu = menu
    }
}
