//
//  EventTapService.swift
//  MacTabSwitcher
//

import Cocoa

// File-scope C-compatible callback; runs on main RunLoop thread.
private func tapCallbackFunction(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passRetained(event) }
    let service = Unmanaged<EventTapService>.fromOpaque(userInfo).takeUnretainedValue()

    // Tap is added to main RunLoop, so we are on the main thread.
    let suppress = MainActor.assumeIsolated {
        service.processEvent(type: type, event: event)
    }

    if type == .tapDisabledByTimeout {
        if let tap = service.eventTap {
            CGEvent.tapEnable(tap: tap, enable: true)
        }
        return Unmanaged.passRetained(event)
    }

    return suppress ? nil : Unmanaged.passRetained(event)
}

class EventTapService {
    /// Return `true` to suppress the event from reaching other apps.
    var onEvent: ((CGEventType, CGEvent) -> Bool)?

    private(set) var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    enum EventTapError: Error {
        case accessibilityNotGranted
        case tapCreationFailed
    }

    func start() throws {
        let trusted = AXIsProcessTrusted()
        if !trusted {
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            AXIsProcessTrustedWithOptions(options)
            throw EventTapError.accessibilityNotGranted
        }

        let eventMask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.keyUp.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue)

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: tapCallbackFunction,
            userInfo: selfPtr
        ) else {
            throw EventTapError.tapCreationFailed
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
    }

    func processEvent(type: CGEventType, event: CGEvent) -> Bool {
        onEvent?(type, event) ?? false
    }
}
