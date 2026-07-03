//
//  CountriesRepositoryTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("CountriesRepository")
struct CountriesRepositoryTests {

    private func seededClient() -> FakeFirebaseClient {

        let countries: [String: Any] = [
            "US": Fixtures.countryDict(overrides: [
                "country_name": "United States",
                "letters_written_to_country": 3
            ]),
            "CA": Fixtures.countryDict(overrides: [
                "country_name": "Canada",
                "longitude": -75.7,
                "latitude": 45.4,
                "letters_written_to_country": 1
            ])
        ]
        let actions: [String: Any] = [
            "a1": Fixtures.actionDict(overrides: ["action_location": "US"])
        ]
        return FakeFirebaseClient(store: [
            "COUNTRIES": Fixtures.data(countries),
            "ACTIONS": Fixtures.data(actions)
        ])
    }

    @Test("fetchCountries injects the Firebase key as the country code")
    func fetchCountriesInjectsCode() async throws {

        let repo = CountriesRepository(client: seededClient())
        let countries = try await repo.fetchCountries()
        #expect(countries.count == 2)

        let us = try #require(countries.first { $0.code == "US" })
        #expect(us.name == "United States")
        #expect(us.letters_written == 3)
        #expect(countries.contains { $0.code == "CA" })
    }

    @Test("fetchCountriesWithActions merges the matching action")
    func fetchCountriesMergesAction() async throws {

        let repo = CountriesRepository(client: seededClient())
        let countries = try await repo.fetchCountriesWithActions()

        let us = try #require(countries.first { $0.code == "US" })
        #expect(us.action?.action_location == "US")

        let ca = try #require(countries.first { $0.code == "CA" })
        #expect(ca.action == nil)
    }

    @Test("save writes the country to its code node")
    func saveWritesCountryNode() async throws {

        let client = FakeFirebaseClient()
        let repo = CountriesRepository(client: client)

        let country = Fixtures.country(code: "FR", overrides: [
            "country_name": "France",
            "letters_written_to_country": 5
        ])
        try await repo.save(country)

        let data = try #require(await client.rawValue(at: "COUNTRIES/FR"))
        let restored = try #require(CountryContact(with: try JSONSerialization.jsonObject(with: data) as? [String: Any]))
        #expect(restored.name == "France")
        #expect(restored.letters_written == 5)
    }
}
