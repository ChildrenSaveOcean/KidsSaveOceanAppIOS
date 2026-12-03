//
//  CountriesRepository.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/3/26.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

// MARK: - CountriesRepository (nodes COUNTRIES, ACTIONS)

struct CountriesRepository: Sendable {

    let client: FirebaseClientProtocol

    func fetchCountries() async throws -> [CountryContact] {

        guard let data = try await client.value(at: FirebasePath.countries) else { return [] }
        return try FirebaseCoding.decodeKeyedCollection(CountryContact.self, from: data, path: FirebasePath.countries)
    }

    func fetchActions() async throws -> [Action] {

        guard let data = try await client.value(at: FirebasePath.actions) else { return [] }
        return try FirebaseCoding
            .decodeCollection(Action.self, from: data, path: FirebasePath.actions)
            .map { $0.value }
    }

    /// Countries with their matching action merged in — the pairing that
    /// old `CountriesService.setup()` did across two callbacks, now one call.
    func fetchCountriesWithActions() async throws -> [CountryContact] {

        async let countriesTask = fetchCountries()
        async let actionsTask = fetchActions()
        var (countries, actions) = try await (countriesTask, actionsTask)

        for action in actions {
            if let index = countries.firstIndex(where: { $0.code == action.location }) {
                countries[index].action = action
            }
        }
        return countries
    }

    func save(_ country: CountryContact) async throws {
        let path = "\(FirebasePath.countries)/\(country.code)"
        let data = try FirebaseCoding.encode(country, path: path)
        try await client.setValue(data, at: path)
    }
}
