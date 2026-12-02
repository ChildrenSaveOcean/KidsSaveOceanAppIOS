//
//  CountriesStore.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import MapKit
import Observation
import os

/// Single source of truth for country contacts (with their actions merged in).
/// Replaces `CountriesService.shared`, `ActionViewModel.shared` and the
/// `.countriesHasBeenLoaded` broadcast.
@Observable
@MainActor
final class CountriesStore {

    private(set) var countries: [CountryContact] = []
    private(set) var loadState: LoadState = .idle
    private(set) var lastWriteError: String?

    @ObservationIgnored private let repository: CountriesRepository
    @ObservationIgnored private var inFlightLoad: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "KidsSaveOcean", category: "CountriesStore")

    init(client: FirebaseClientProtocol) {
        self.repository = CountriesRepository(client: client)
    }

    /// Fetches countries and actions. A refresh after the first successful
    /// load keeps `loadState == .loaded` (no spinner) and keeps the old data
    /// if it fails.
    func load() async {

        // Concurrent callers wait for the load already running instead of
        // returning before its data arrives.
        if let inFlightLoad {
            await inFlightLoad.value
            return
        }
        let task = Task { await fetch() }
        inFlightLoad = task
        await task.value
        inFlightLoad = nil
    }

    private func fetch() async {

        if !loadState.isLoaded { loadState = .loading }

        do {
            countries = try await repository.fetchCountriesWithActions()
            loadState = .loaded
        } catch {
            logger.error("Loading countries failed: \(String(describing: error), privacy: .public)")
            if !loadState.isLoaded { loadState = .failed(String(describing: error)) }
        }
    }

    func contact(code: String) -> CountryContact? {
        countries.first { $0.code == code }
    }

    /// Countries with at least one letter, most letters first.
    var leaderboard: [CountryContact] {
        countries
            .filter { $0.lettersWritten > 0 }
            .sorted { $0.lettersWritten > $1.lettersWritten }
    }

    /// The country whose capital is nearest to `location`, falling back to the
    /// device region. Replaces `CountriesService.getUserCountry()`.
    func userCountry(near location: CLLocation?, regionCode: String? = Locale.current.region?.identifier) -> CountryContact? {

        if let location {
            let userPoint = MKMapPoint(location.coordinate)
            let nearest = countries
                .compactMap { country in country.coordinates.map { (country, MKMapPoint($0).distance(to: userPoint)) } }
                .min { $0.1 < $1.1 }?
                .0
            if let nearest { return nearest }
        }
        return countries.first { $0.code == regionCode }
    }

    /// Records one more letter for `code`, then refreshes so counts written by
    /// other users show up too (same as the old `setup()` re-run).
    func recordLetter(forCountry code: String) async {

        guard let index = countries.firstIndex(where: { $0.code == code }) else { return }
        countries[index].lettersWritten += 1

        do {
            try await repository.save(countries[index])
            lastWriteError = nil
        } catch {
            logger.error("Saving letter count failed: \(String(describing: error), privacy: .public)")
            lastWriteError = String(describing: error)
        }
        await load()
    }
}
