//
//  SwitcherState.swift
//  MacTabSwitcher
//

struct SwitcherState {
    var candidates: [WindowCandidate]
    var selectedIndex: Int
    var isVisible: Bool

    static let empty = SwitcherState(candidates: [], selectedIndex: 0, isVisible: false)
}
