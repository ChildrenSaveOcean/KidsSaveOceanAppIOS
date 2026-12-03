//
//  UserRepositoryTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("UserRepository")
struct UserRepositoryTests {

    @Test("fetch returns nil when the user node is absent")
    func fetchMissingReturnsNil() async throws {

        let repo = UserRepository(client: FakeFirebaseClient())
        let user = try await repo.fetch(uid: "uid-1")
        #expect(user == nil)
    }

    @Test("fetch decodes the user from its node")
    func fetchDecodes() async throws {

        let client = FakeFirebaseClient(store: [
            "USERS/uid-1": Fixtures.data(Fixtures.userDict(overrides: [
                "dash_wrote_a_letter_about_climate": true,
                "user_letters_written": 6,
                "user_person_type": 1,
                "hijack_policy_selected": "hp_1",
                "signatures_pledged": 2,
                "location_id": "loc_1"
            ]))
        ])
        let repo = UserRepository(client: client)

        let user = try #require(try await repo.fetch(uid: "uid-1"))
        #expect(user.writeLetterAboutClimate == true)
        #expect(user.lettersWritten == 6)
        #expect(user.userType == .teacher)
        #expect(user.hijackPolicySelected == "hp_1")
    }

    @Test("save writes an encoded user that fetch can read back")
    func saveRoundTrip() async throws {

        let client = FakeFirebaseClient()
        let repo = UserRepository(client: client)

        var user = User()
        user.lettersWritten = 11
        user.userType = .other
        try await repo.save(user, uid: "uid-9")

        let restored = try #require(try await repo.fetch(uid: "uid-9"))
        #expect(restored.lettersWritten == 11)
        #expect(restored.userType == .other)
    }
}
