//
//  ActionTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("Action model")
struct ActionTests {

    @Test("round-trips through Firebase field names")
    func roundTrip() throws {

        let action = try #require(Action(with: Fixtures.actionDict(overrides: [
            "action_description": "Write a letter",
            "action_link": "https://example.com/action",
            "action_location": "US"
        ])))
        #expect(action.action_description == "Write a letter")
        #expect(action.action_link == "https://example.com/action")
        #expect(action.action_location == "US")

        let encoded = try #require(action.dictionaryRepresentation)
        #expect(encoded["action_description"] as? String == "Write a letter")
        #expect(encoded["action_link"] as? String == "https://example.com/action")
        #expect(encoded["action_location"] as? String == "US")
    }
}
