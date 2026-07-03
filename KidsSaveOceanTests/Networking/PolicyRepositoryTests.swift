//
//  PolicyRepositoryTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("PolicyRepository")
struct PolicyRepositoryTests {

    @Test("fetchPolicies injects the Firebase key as id")
    func fetchPoliciesInjectsID() async throws {

        let policies: [String: Any] = [
            "hp_1": Fixtures.hijackPolicyDict(overrides: ["description": "Ban plastics", "summary": "S1", "votes": 4]),
            "hp_2": Fixtures.hijackPolicyDict(overrides: ["description": "Clean oceans", "summary": "S2", "votes": 9])
        ]
        let client = FakeFirebaseClient(store: ["HIJACK_POLICIES": Fixtures.data(policies)])
        let repo = PolicyRepository(client: client)

        let result = try await repo.fetchPolicies()
        #expect(result.count == 2)
        let first = try #require(result.first { $0.id == "hp_1" })
        #expect(first.description == "Ban plastics")
        #expect(first.votes == 4)
    }

    @Test("fetchLocations injects the Firebase key as id")
    func fetchLocationsInjectsID() async throws {

        let locations: [String: Any] = [
            "loc_1": Fixtures.hijackLocationDict(overrides: ["location": "California"]),
            "loc_2": Fixtures.hijackLocationDict(overrides: ["location": "Oregon"])
        ]
        let client = FakeFirebaseClient(store: ["HIJACK_POLICY_LOCATIONS": Fixtures.data(locations)])
        let repo = PolicyRepository(client: client)

        let result = try await repo.fetchLocations()
        #expect(result.contains { $0.id == "loc_1" && $0.location == "California" })
        #expect(result.contains { $0.id == "loc_2" && $0.location == "Oregon" })
    }

    @Test("updateVotes writes a scalar int to the votes child path")
    func updateVotesWritesScalar() async throws {

        let client = FakeFirebaseClient()
        let repo = PolicyRepository(client: client)

        try await repo.updateVotes(policyID: "hp_5", value: 42)

        let data = try #require(await client.rawValue(at: "HIJACK_POLICIES/hp_5/votes"))
        let value = try JSONDecoder().decode(Int.self, from: data)
        #expect(value == 42)
    }
}
