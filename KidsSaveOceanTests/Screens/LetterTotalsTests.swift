//
//  LetterTotalsTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@Suite("LetterTotals")
struct LetterTotalsTests {

    private func country(_ code: String, letters: Int) -> CountryContact {
        Fixtures.country(code: code, overrides: ["letters_written_to_country": letters])
    }

    @Test("sums letters and counts countries on the leaderboard")
    func sums() {

        let totals = LetterTotals.make(
            leaderboard: [country("AE", letters: 13), country("AT", letters: 3), country("US", letters: 2)],
            cachedLetters: 99, cachedCountries: 99
        )

        #expect(totals == LetterTotals(letters: 18, countries: 3))
    }

    @Test("falls back to the saved totals while nothing is loaded")
    func fallsBack() {

        let totals = LetterTotals.make(leaderboard: [], cachedLetters: 31, cachedCountries: 14)

        #expect(totals == LetterTotals(letters: 31, countries: 14))
    }

    @MainActor
    @Test("current reads the store's leaderboard, ignoring countries without letters")
    func current() async {

        let client = FakeFirebaseClient(store: ["COUNTRIES": Fixtures.data([
            "AE": Fixtures.countryDict(overrides: ["country_name": "United Arab Emirates", "letters_written_to_country": 13]),
            "AT": Fixtures.countryDict(overrides: ["country_name": "Austria", "letters_written_to_country": 3]),
            "FR": Fixtures.countryDict(overrides: ["country_name": "France", "letters_written_to_country": 0])
        ]), "ACTIONS": Fixtures.data(["a1": Fixtures.actionDict()])])
        let store = CountriesStore(client: client)
        await store.load()

        #expect(LetterTotals.current(in: store) == LetterTotals(letters: 16, countries: 2))
    }
}
