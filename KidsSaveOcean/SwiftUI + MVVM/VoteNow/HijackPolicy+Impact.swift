//
//  HijackPolicy+Impact.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

/// Impact and difficulty scores shown for a policy on the Vote Now screen.
struct PolicyImpact: Equatable, Sendable {
    let impact: Double
    let difficulty: Double
    let impactToDifficulty: Double
}

extension HijackPolicy {

    /// Fixed scores per policy id; these are not stored in Firebase.
    static let impactScores: [String: PolicyImpact] = [
        "hijack_policy_01": PolicyImpact(impact: 7.2, difficulty: 5.5, impactToDifficulty: 1.3),
        "hijack_policy_02": PolicyImpact(impact: 8.8, difficulty: 6.0, impactToDifficulty: 1.5),
        "hijack_policy_03": PolicyImpact(impact: 6.8, difficulty: 5.2, impactToDifficulty: 1.3),
        "hijack_policy_04": PolicyImpact(impact: 8.8, difficulty: 7.8, impactToDifficulty: 1.1),
        "hijack_policy_05": PolicyImpact(impact: 8.0, difficulty: 5.3, impactToDifficulty: 1.5),
        "hijack_policy_06": PolicyImpact(impact: 7.0, difficulty: 6.0, impactToDifficulty: 1.2),
        "hijack_policy_07": PolicyImpact(impact: 8.5, difficulty: 4.5, impactToDifficulty: 1.9),
        "hijack_policy_08": PolicyImpact(impact: 9.2, difficulty: 5.3, impactToDifficulty: 1.7),
        "hijack_policy_09": PolicyImpact(impact: 7.2, difficulty: 5.7, impactToDifficulty: 1.3),
        "hijack_policy_10": PolicyImpact(impact: 8.2, difficulty: 6.0, impactToDifficulty: 1.4)
    ]

    var impact: PolicyImpact? { Self.impactScores[id] }
}

extension User {

    /// Only students vote, and only once.
    var canVoteForPolicy: Bool {
        userType == .student && hijackPolicySelected.isEmpty
    }
}
