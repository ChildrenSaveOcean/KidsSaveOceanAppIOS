//
//  HijackPolicyImpactTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@Suite("Vote Now display rules")
struct HijackPolicyImpactTests {

    private func policy(id: String) -> HijackPolicy {
        HijackPolicy(id: id, description: "Policy", summary: "Summary", votes: 0)
    }

    @Test("known policies have fixed impact scores")
    func knownPolicy() {
        #expect(policy(id: "hijack_policy_07").impact == PolicyImpact(impact: 8.5, difficulty: 4.5, impactToDifficulty: 1.9))
        #expect(HijackPolicy.impactScores.count == 10)
    }

    @Test("unknown policies have no scores")
    func unknownPolicy() {
        #expect(policy(id: "hijack_policy_99").impact == nil)
    }

    @Test("only students who have not voted can vote", arguments: [
        (UserType.student, "", true),
        (UserType.student, "hijack_policy_01", false),
        (UserType.teacher, "", false),
        (UserType.other, "", false)
    ])
    func canVote(userType: UserType, selected: String, expected: Bool) {
        var user = Fixtures.user()
        user.userType = userType
        user.hijackPolicySelected = selected
        #expect(user.canVoteForPolicy == expected)
    }
}
