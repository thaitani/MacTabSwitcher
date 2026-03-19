//
//  LoadSwitchCandidatesUseCase.swift
//  MacTabSwitcher
//

import Darwin

struct LoadSwitchCandidatesUseCase {
    let enumerator: CGWindowEnumerator
    let rankForPID: (pid_t) -> Int

    func execute() -> [WindowCandidate] {
        enumerator.enumerate().enumerated().sorted { lhs, rhs in
            let leftRank = rankForPID(lhs.element.ownerPID)
            let rightRank = rankForPID(rhs.element.ownerPID)

            if leftRank != rightRank {
                return leftRank > rightRank
            }

            return lhs.offset < rhs.offset
        }.map(\.element)
    }
}
