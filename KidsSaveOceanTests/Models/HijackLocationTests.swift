//
//  HijackLocationTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("HijackLocation model")
struct HijackLocationTests {

    @Test("round-trips (id injected outside CodingKeys)")
    func roundTrip() throws {

        let location = try #require(HijackLocation(with: Fixtures.hijackLocationDict(overrides: [
            "location": "California"
        ])))
        #expect(location.location == "California")
        #expect(location.id == "")

        let encoded = try #require(location.dictionaryRepresentation)
        #expect(encoded["location"] as? String == "California")
        #expect(encoded["id"] == nil)
    }
}
