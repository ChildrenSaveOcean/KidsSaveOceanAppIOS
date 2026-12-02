//
//  PolicyStoreTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("PolicyStore")
struct PolicyStoreTests {

    private func seededClient() -> FakeFirebaseClient {
        FakeFirebaseClient(store: [
            "HIJACK_POLICIES": Fixtures.data([
                "hijack_policy_02": Fixtures.hijackPolicyDict(overrides: ["votes": 4]),
                "hijack_policy_01": Fixtures.hijackPolicyDict()
            ]),
            "HIJACK_POLICY_LOCATIONS": Fixtures.data([
                "loc_2": Fixtures.hijackLocationDict(overrides: ["location": "Oregon"]),
                "loc_1": Fixtures.hijackLocationDict(overrides: ["location": "California"])
            ])
        ])
    }

    @Test("load fills policies and locations with their keys as ids")
    func load() async {

        let store = PolicyStore(client: seededClient())
        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.sortedPolicies.map(\.id) == ["hijack_policy_01", "hijack_policy_02"])
        #expect(store.sortedLocations.map(\.location) == ["California", "Oregon"])
        #expect(store.location(id: "loc_2")?.location == "Oregon")
    }

    @Test("load with empty nodes is loaded and empty")
    func loadEmpty() async {

        let store = PolicyStore(client: FakeFirebaseClient())
        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.policies.isEmpty)
        #expect(store.locations.isEmpty)
    }

    @Test("vote adds one and writes the new total")
    func vote() async throws {

        let client = seededClient()
        let store = PolicyStore(client: client)
        await store.load()

        await store.vote(forPolicy: "hijack_policy_02")

        #expect(store.policy(id: "hijack_policy_02")?.votes == 5)
        let data = try #require(await client.rawValue(at: "HIJACK_POLICIES/hijack_policy_02/votes"))
        #expect(try JSONDecoder().decode(Int.self, from: data) == 5)
    }
}
