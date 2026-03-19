//
//  LoadSwitchCandidatesUseCase.swift
//  MacTabSwitcher
//

struct LoadSwitchCandidatesUseCase {
    let enumerator: CGWindowEnumerator

    func execute() -> [WindowCandidate] {
        enumerator.enumerate()
    }
}
