//
//  HijackPolicyTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("HijackPolicy model")
struct HijackPolicyTests {

    @Test("round-trips (id injected outside CodingKeys)")
    func roundTrip() throws {

        var policy = try #require(HijackPolicy(with: Fixtures.hijackPolicyDict(overrides: [
            "description": "Ban single-use plastics",
            "summary": "Short summary",
            "votes": 17
        ])))
        #expect(policy.description == "Ban single-use plastics")
        #expect(policy.summary == "Short summary")
        #expect(policy.votes == 17)
        // id is not part of CodingKeys; the repository injects the Firebase key.
        #expect(policy.id == "")

        policy.id = "hijack_policy_01"
        let encoded = try #require(policy.dictionaryRepresentation)
        #expect(encoded["votes"] as? Int == 17)
        #expect(encoded["description"] as? String == "Ban single-use plastics")
        #expect(encoded["summary"] as? String == "Short summary")
        #expect(encoded["id"] == nil)
    }
}
