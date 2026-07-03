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
        return try FirebaseCoding
            .decodeCollection(CountryContact.self, from: data, path: FirebasePath.countries)
            .map { key, country in
                country.code = key
                return country
            }
    }

    func fetchActions() async throws -> [Action] {

        guard let data = try await client.value(at: FirebasePath.actions) else { return [] }
        return try FirebaseCoding
            .decodeCollection(Action.self, from: data, path: FirebasePath.actions)
            .map { $0.value }
    }

    /// Countries with their matching action merged in — the pairing that
    /// `CountriesService.setup()` did across two callbacks, now one call.
    func fetchCountriesWithActions() async throws -> [CountryContact] {

        async let countriesTask = fetchCountries()
        async let actionsTask = fetchActions()
        let (countries, actions) = try await (countriesTask, actionsTask)

        for action in actions {
            countries.first { $0.code == action.action_location }?.action = action
        }
        return countries
    }

    func save(_ country: CountryContact) async throws {
        let path = "\(FirebasePath.countries)/\(country.code)"
        let data = try FirebaseCoding.encode(country, path: path)
        try await client.setValue(data, at: path)
    }
}
