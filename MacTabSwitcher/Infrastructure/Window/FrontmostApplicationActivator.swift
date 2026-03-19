//
//  FrontmostApplicationActivator.swift
//  MacTabSwitcher
//

import Cocoa
import ApplicationServices

struct FrontmostApplicationActivator {
    func activate(window: WindowCandidate) {
        guard let app = NSRunningApplication(processIdentifier: window.ownerPID) else { return }

        app.activate(options: [.activateAllWindows, .activateIgnoringOtherApps])

        guard let targetWindow = findAXWindow(for: window) else { return }

        AXUIElementPerformAction(targetWindow, kAXRaiseAction as CFString)
        AXUIElementSetAttributeValue(targetWindow, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementSetAttributeValue(targetWindow, kAXFocusedAttribute as CFString, kCFBooleanTrue)
    }

    private func findAXWindow(for candidate: WindowCandidate) -> AXUIElement? {
        let applicationElement = AXUIElementCreateApplication(candidate.ownerPID)

        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            applicationElement,
            kAXWindowsAttribute as CFString,
            &value
        )

        guard
            result == .success,
            let windows = value as? [AXUIElement]
        else { return nil }

        if let matchingWindow = windows.first(where: { windowMatches($0, candidate: candidate) }) {
            return matchingWindow
        }

        return windows.first(where: { title(of: $0) == candidate.windowTitle })
    }

    private func windowMatches(_ window: AXUIElement, candidate: WindowCandidate) -> Bool {
        if let windowNumber = windowNumber(of: window), windowNumber == candidate.windowID {
            return true
        }

        return title(of: window) == candidate.windowTitle
    }

    private func windowNumber(of window: AXUIElement) -> CGWindowID? {
        var value: CFTypeRef?
        let attributeName = "AXWindowNumber" as CFString
        let result = AXUIElementCopyAttributeValue(window, attributeName, &value)
        guard result == .success else { return nil }

        if let number = value as? NSNumber {
            return CGWindowID(number.uint32Value)
        }

        return nil
    }

    private func title(of window: AXUIElement) -> String? {
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(window, kAXTitleAttribute as CFString, &value)
        guard result == .success else { return nil }
        return value as? String
    }
}
