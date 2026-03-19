//
//  AppDelegate.swift
//  MacTabSwitcher
//
//  Created by TOSHIKI HAITANI on 2026/03/19.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    private var menuBarController: MenuBarController?
    private var environment: AppEnvironment?

    func applicationDidFinishLaunching(_ notification: Notification) {
        menuBarController = MenuBarController()
        menuBarController?.setup()

        environment = AppEnvironment()
        environment?.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        environment?.stop()
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
}

