//
//  SwitcherViewModel.swift
//  MacTabSwitcher
//

import Foundation

class SwitcherViewModel {
    private(set) var candidates: [WindowCandidate] = []
    private(set) var selectedIndex: Int = 0
    private(set) var isVisible: Bool = false

    var onUpdate: (() -> Void)?

    var selectedCandidate: WindowCandidate? {
        guard candidates.indices.contains(selectedIndex) else { return nil }
        return candidates[selectedIndex]
    }

    func show(candidates: [WindowCandidate]) {
        self.candidates = candidates
        // Start at index 1 (next app), like standard Alt+Tab behavior.
        self.selectedIndex = candidates.count > 1 ? 1 : 0
        self.isVisible = true
        onUpdate?()
    }

    func hide() {
        candidates = []
        selectedIndex = 0
        isVisible = false
        onUpdate?()
    }

    func moveNext() {
        guard !candidates.isEmpty else { return }
        selectedIndex = (selectedIndex + 1) % candidates.count
        onUpdate?()
    }

    func movePrevious() {
        guard !candidates.isEmpty else { return }
        selectedIndex = (selectedIndex - 1 + candidates.count) % candidates.count
        onUpdate?()
    }
}
