//
//  CGWindowEnumerator.swift
//  MacTabSwitcher
//

import Cocoa

struct CGWindowEnumerator {
    private let ownPID: pid_t

    init() {
        ownPID = ProcessInfo.processInfo.processIdentifier
    }

    func enumerate() -> [WindowCandidate] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let windowList = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[CFString: Any]] else {
            return []
        }

        return windowList.compactMap { dict in
            guard
                let pid = dict[kCGWindowOwnerPID] as? pid_t,
                pid != ownPID,
                let layer = dict[kCGWindowLayer] as? Int,
                layer == 0,
                let boundsDict = dict[kCGWindowBounds] as? [String: CGFloat],
                let appName = dict[kCGWindowOwnerName] as? String,
                !appName.isEmpty
            else { return nil }

            let width = boundsDict["Width"] ?? 0
            let height = boundsDict["Height"] ?? 0
            guard width > 100 && height > 100 else { return nil }

            let windowID = dict[kCGWindowNumber] as? CGWindowID ?? 0
            let title = dict[kCGWindowName] as? String ?? ""
            let bounds = CGRect(
                x: boundsDict["X"] ?? 0,
                y: boundsDict["Y"] ?? 0,
                width: width,
                height: height
            )

            let icon = NSRunningApplication(processIdentifier: pid)?.icon

            return WindowCandidate(
                windowID: windowID,
                ownerPID: pid,
                appName: appName,
                windowTitle: title,
                bounds: bounds,
                layer: layer,
                icon: icon
            )
        }
    }
}
