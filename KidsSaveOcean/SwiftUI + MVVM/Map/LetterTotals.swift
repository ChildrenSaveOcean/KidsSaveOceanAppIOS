//
//  LetterTotals.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

/// The two big numbers on the Map tab: letters written worldwide and the
/// number of countries that received letters.
struct LetterTotals: Equatable, Sendable {

    let letters: Int
    let countries: Int

    /// Totals over `leaderboard` (countries with at least one letter). While
    /// nothing has loaded yet, the last saved totals are shown instead, like
    /// the UIKit Map screen did.
    static func make(leaderboard: [CountryContact], cachedLetters: Int, cachedCountries: Int) -> LetterTotals {

        let letters = leaderboard.reduce(0) { $0 + $1.lettersWritten }
        return LetterTotals(
            letters: letters > 0 ? letters : cachedLetters,
            countries: leaderboard.isEmpty ? cachedCountries : leaderboard.count
        )
    }

    /// Totals from the store, falling back to the values saved last time.
    @MainActor
    static func current(in store: CountriesStore) -> LetterTotals {
        make(leaderboard: store.leaderboard,
             cachedLetters: UserDefaultsHelper.letterNumber(),
             cachedCountries: UserDefaultsHelper.countryLetterNumber())
    }

    /// Saves loaded totals for the next launch's first frame.
    func save() {
        UserDefaultsHelper.saveLetterNumber(letters)
        UserDefaultsHelper.saveCountryLetterNumber(countries)
    }
}
