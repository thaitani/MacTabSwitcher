//
//  AppEnvironment.swift
//  MacTabSwitcher
//

import Cocoa

class AppEnvironment {
    private let eventTapService = EventTapService()
    private let stateMachine = ShortcutStateMachine()
    private let windowEnumerator = CGWindowEnumerator()
    private let activator = FrontmostApplicationActivator()

    private let viewModel = SwitcherViewModel()
    private let windowController: SwitcherWindowController
    private var hasShownScreenRecordingNotice = false
    private var activationObserver: NSObjectProtocol?
    private var activationRanks: [pid_t: Int] = [:]
    private var activationSequence: Int = 0

    private lazy var loadCandidatesUseCase = LoadSwitchCandidatesUseCase(
        enumerator: windowEnumerator,
        rankForPID: { [weak self] pid in
            self?.activationRanks[pid] ?? 0
        }
    )

    init() {
        windowController = SwitcherWindowController(viewModel: viewModel)
        setupActivationTracking()
        setupBindings()
    }

    func start() {
        do {
            try eventTapService.start()
        } catch EventTapService.EventTapError.accessibilityNotGranted {
            showAccessibilityAlert()
        } catch {
            showAlert(title: "Error", message: "Failed to start event tap: \(error)")
        }
    }

    func stop() {
        eventTapService.stop()
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
            self.activationObserver = nil
        }
    }

    private func setupBindings() {
        eventTapService.onEvent = { [weak self] type, event in
            guard let self else { return false }
            return stateMachine.handle(type: type, event: event)
        }

        stateMachine.onShowSwitcher = { [weak self] in
            guard let self else { return }
            let candidates = loadCandidatesUseCase.execute()
            guard !candidates.isEmpty else { return }
            showScreenRecordingNoticeIfNeeded(for: candidates)
            viewModel.show(candidates: candidates)
            windowController.showCentered()
        }

        stateMachine.onMoveNext = { [weak self] in
            self?.viewModel.moveNext()
        }

        stateMachine.onMovePrevious = { [weak self] in
            self?.viewModel.movePrevious()
        }

        stateMachine.onCommit = { [weak self] in
            guard let self else { return }
            if let candidate = viewModel.selectedCandidate {
                activator.activate(window: candidate)
            }
            viewModel.hide()
            windowController.close()
        }

        stateMachine.onCancel = { [weak self] in
            guard let self else { return }
            viewModel.hide()
            windowController.close()
        }
    }

    private func showAccessibilityAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = "MacTabSwitcher needs Accessibility access to monitor keyboard shortcuts.\n\nPlease grant access in System Settings > Privacy & Security > Accessibility, then relaunch the app."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Quit")
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
        }
        NSApp.terminate(nil)
    }

    private func showAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .critical
        alert.runModal()
    }

    private func showScreenRecordingNoticeIfNeeded(for candidates: [WindowCandidate]) {
        guard !hasShownScreenRecordingNotice else { return }
        guard !CGPreflightScreenCaptureAccess() else { return }
        guard candidates.contains(where: \.windowTitle.isEmpty) else { return }

        hasShownScreenRecordingNotice = true

        let alert = NSAlert()
        alert.messageText = "Screen Recording Permission Recommended"
        alert.informativeText = "MacTabSwitcher can work without Screen Recording permission, but some window titles may be hidden.\n\nIf you want to distinguish multiple windows from the same app, grant access in System Settings > Privacy & Security > Screen & System Audio Recording."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Request Permission")
        alert.addButton(withTitle: "Continue")
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            requestScreenRecordingPermission()
        }
    }

    private func requestScreenRecordingPermission() {
        if CGRequestScreenCaptureAccess() {
            return
        }

        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!)
    }

    private func setupActivationTracking() {
        if let frontmostPID = NSWorkspace.shared.frontmostApplication?.processIdentifier {
            recordActivation(for: frontmostPID)
        }

        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard
                let self,
                let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            else { return }

            recordActivation(for: application.processIdentifier)
        }
    }

    private func recordActivation(for pid: pid_t) {
        activationSequence += 1
        activationRanks[pid] = activationSequence
    }
}
