//
//  FrontmostApplicationActivator.swift
//  MacTabSwitcher
//

import Cocoa

struct FrontmostApplicationActivator {
    func activate(pid: pid_t) {
        guard let app = NSRunningApplication(processIdentifier: pid) else { return }
        app.activate()
    }
}
