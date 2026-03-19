//
//  ShortcutStateMachine.swift
//  MacTabSwitcher
//

import CoreGraphics

private let kTabKeyCode: CGKeyCode = 48
private let kReturnKeyCode: CGKeyCode = 36
private let kEscapeKeyCode: CGKeyCode = 53
private let kLeftArrowKeyCode: CGKeyCode = 123
private let kRightArrowKeyCode: CGKeyCode = 124
private let kDownArrowKeyCode: CGKeyCode = 125
private let kUpArrowKeyCode: CGKeyCode = 126

class ShortcutStateMachine {
    enum State { case idle, switching }
    private(set) var state: State = .idle

    var onShowSwitcher: (() -> Void)?
    var onMoveNext: (() -> Void)?
    var onMovePrevious: (() -> Void)?
    var onCommit: (() -> Void)?
    var onCancel: (() -> Void)?

    /// Returns `true` if the event should be suppressed.
    func handle(type: CGEventType, event: CGEvent) -> Bool {
        switch state {
        case .idle:
            return handleIdle(type: type, event: event)
        case .switching:
            return handleSwitching(type: type, event: event)
        }
    }

    private func handleIdle(type: CGEventType, event: CGEvent) -> Bool {
        guard type == .keyDown else { return false }
        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags
        guard keyCode == kTabKeyCode, flags.contains(.maskAlternate) else { return false }

        state = .switching
        onShowSwitcher?()
        if flags.contains(.maskShift) {
            onMovePrevious?()
        }
        // Without Shift: ViewModel starts at index 1 (next app) already.
        return true
    }

    private func handleSwitching(type: CGEventType, event: CGEvent) -> Bool {
        if type == .flagsChanged {
            let flags = event.flags
            if !flags.contains(.maskAlternate) {
                commit()
            }
            return false
        }

        guard type == .keyDown else { return false }
        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags

        if keyCode == kTabKeyCode && flags.contains(.maskAlternate) {
            if flags.contains(.maskShift) {
                onMovePrevious?()
            } else {
                onMoveNext?()
            }
            return true
        }

        if keyCode == kReturnKeyCode {
            commit()
            return true
        }

        if keyCode == kRightArrowKeyCode || keyCode == kDownArrowKeyCode {
            onMoveNext?()
            return true
        }

        if keyCode == kLeftArrowKeyCode || keyCode == kUpArrowKeyCode {
            onMovePrevious?()
            return true
        }

        if keyCode == kEscapeKeyCode {
            cancel()
            return true
        }

        return false
    }

    private func commit() {
        state = .idle
        onCommit?()
    }

    private func cancel() {
        state = .idle
        onCancel?()
    }
}
