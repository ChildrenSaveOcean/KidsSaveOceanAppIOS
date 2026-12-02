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

    @Test("reload keeps the loaded state and data while its request is in flight")
    func reloadStaysLoaded() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = PolicyStore(client: client)
        await store.load()
        await client.hold()

        let reload = Task { await store.load() }
        await client.waitForReads(at: "HIJACK_POLICIES", count: 2)
        #expect(store.loadState == .loaded)
        #expect(store.policies.count == 2)

        await client.release()
        await reload.value
        #expect(store.loadState == .loaded)
    }

    @Test("a failed reload keeps the loaded state and the old data")
    func failedReloadKeepsData() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = PolicyStore(client: client)
        await store.load()
        await client.failReads()

        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.policies.count == 2)
        #expect(store.locations.count == 2)
    }

    @Test("concurrent loads share one request and all callers get its data")
    func concurrentLoadsShareRequest() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = PolicyStore(client: client)
        await client.hold()

        let first = Task { await store.load(); return store.policies.count }
        await client.waitForReads(at: "HIJACK_POLICIES")
        #expect(store.loadState == .loading)
        let second = Task { await store.load(); return store.policies.count }
        await Task.yield()   // let `second` reach the shared in-flight load

        await client.release()
        #expect(await first.value == 2)
        #expect(await second.value == 2)
        #expect(await client.readCount(at: "HIJACK_POLICIES") == 1)
        #expect(await client.readCount(at: "HIJACK_POLICY_LOCATIONS") == 1)
    }
}
