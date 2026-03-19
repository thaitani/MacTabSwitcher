//
//  WindowCandidate.swift
//  MacTabSwitcher
//

import Cocoa

struct WindowCandidate {
    let windowID: CGWindowID
    let ownerPID: pid_t
    let appName: String
    let windowTitle: String
    let bounds: CGRect
    let layer: Int
    let icon: NSImage?

    var displayTitle: String {
        windowTitle.isEmpty ? appName : windowTitle
    }
}
