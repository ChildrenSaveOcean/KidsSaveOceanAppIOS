//
//  UserStoreTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("UserStore")
struct UserStoreTests {

    private func makeStore(_ client: FakeFirebaseClient) -> UserStore {
        UserStore(client: client, persistLocally: { _ in })
    }

    private func savedUser(_ client: FakeFirebaseClient, uid: String = "test-uid") async throws -> User {
        let data = try #require(await client.rawValue(at: "USERS/\(uid)"))
        return try FirebaseCoding.decode(User.self, from: data, path: "USERS/\(uid)")
    }

    @Test("load decodes the existing user and marks it loaded")
    func loadExisting() async throws {

        let client = FakeFirebaseClient(store: [
            "USERS/test-uid": Fixtures.data(Fixtures.userDict(overrides: ["user_letters_written": 4]))
        ])
        let store = makeStore(client)

        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.user.lettersWritten == 4)
    }

    @Test("load on first launch keeps a fresh user and is still loaded")
    func loadMissingNode() async {

        let store = makeStore(FakeFirebaseClient())
        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.user.lettersWritten == 0)
    }

    @Test("load on first launch creates the user node, keeping choices made before load")
    func loadMissingNodeCreatesNode() async throws {

        let client = FakeFirebaseClient()
        let store = makeStore(client)

        store.setUserType(.teacher)
        await store.load()

        #expect(try await savedUser(client).userType == .teacher)
    }

    @Test("load signs in anonymously when there is no uid")
    func loadSignsIn() async throws {

        let client = FakeFirebaseClient(uid: nil)
        let store = makeStore(client)

        await store.load()
        await store.incrementLettersWritten().value

        #expect(try await savedUser(client, uid: "anon-uid").lettersWritten == 1)
    }

    @Test("save before load does not overwrite remote data")
    func saveBeforeLoadIsLocalOnly() async {

        let client = FakeFirebaseClient()
        var mirrored = 0
        let store = UserStore(client: client, persistLocally: { _ in mirrored += 1 })

        await store.incrementLettersWritten().value

        #expect(mirrored == 1)
        #expect(await client.rawValue(at: "USERS/test-uid") == nil)
    }

    @Test("setTask updates state immediately and persists it")
    func setTask() async throws {

        let client = FakeFirebaseClient()
        let store = makeStore(client)
        await store.load()

        let save = store.setTask(.protest, completed: true)
        #expect(store.user.protest)

        await save.value
        #expect(try await savedUser(client).protest)
    }

    @Test("joinCampaign sets location and resets the user's tally")
    func joinCampaign() async throws {

        let client = FakeFirebaseClient()
        let store = makeStore(client)
        await store.load()

        let campaign = Campaign(id: "camp_1", hijackPolicy: "hp_1", live: true, locationId: "loc_1",
                                signaturesCollected: 10, signaturesRequired: 100)
        store.joinCampaign(campaign)
        store.addCollectedSignatures(5)
        await store.flush()

        let saved = try await savedUser(client)
        #expect(saved.locationId == "loc_1")
        #expect(saved.campaign == UserCampaign(id: "camp_1", signaturesCollected: 5))
    }

    @Test("addCollectedSignatures without a campaign does nothing")
    func addSignaturesWithoutCampaign() async {

        let store = makeStore(FakeFirebaseClient())
        await store.load()

        #expect(store.addCollectedSignatures(5) == nil)
        #expect(store.user.campaign == nil)
    }
}
