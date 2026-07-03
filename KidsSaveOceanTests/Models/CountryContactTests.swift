//
//  CountryContactTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("CountryContact model")
struct CountryContactTests {

    @Test("decodes coordinates and Firebase names")
    func decode() throws {

        let contact = try #require(CountryContact(with: Fixtures.countryDict(overrides: [
            "country_name": "United States",
            "country_address": "1600 Pennsylvania Ave",
            "longitude": -77.0365,
            "latitude": 38.8977,
            "country_number": 5,
            "country_head_of_state_title": "President",
            "letters_written_to_country": 42
        ])))
        #expect(contact.name == "United States")
        #expect(contact.address == "1600 Pennsylvania Ave")
        #expect(contact.number == 5)
        #expect(contact.head_of_state == "President")
        #expect(contact.letters_written == 42)
        #expect(contact.coordinates?.latitude == 38.8977)
        #expect(contact.coordinates?.longitude == -77.0365)
    }
}
