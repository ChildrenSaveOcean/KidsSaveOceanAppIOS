//
//  PolicyStore.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation
import os

/// Single source of truth for hijack policies and their locations.
/// Replaces `HijackPoliciesViewModel.shared`, `HijackPLocationViewModel.shared`
/// and the `.policiesHaveBeenLoaded` broadcast.
@Observable
@MainActor
final class PolicyStore {

    private(set) var policies: [HijackPolicy] = []
    private(set) var locations: [HijackLocation] = []
    private(set) var loadState: LoadState = .idle
    private(set) var lastWriteError: String?

    @ObservationIgnored private let repository: PolicyRepository
    @ObservationIgnored private var inFlightLoad: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "KidsSaveOcean", category: "PolicyStore")

    init(client: FirebaseClientProtocol) {
        self.repository = PolicyRepository(client: client)
    }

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
            async let fetchedPolicies = repository.fetchPolicies()
            async let fetchedLocations = repository.fetchLocations()
            (policies, locations) = try await (fetchedPolicies, fetchedLocations)
            loadState = .loaded
        } catch {
            logger.error("Loading policies failed: \(String(describing: error), privacy: .public)")
            if !loadState.isLoaded { loadState = .failed(String(describing: error)) }
        }
    }

    /// Policies in a stable order for pickers.
    var sortedPolicies: [HijackPolicy] { policies.sorted { $0.id < $1.id } }

    /// Locations sorted by name for pickers.
    var sortedLocations: [HijackLocation] { locations.sorted { $0.location < $1.location } }

    func policy(id: String) -> HijackPolicy? {
        policies.first { $0.id == id }
    }

    func location(id: String) -> HijackLocation? {
        locations.first { $0.id == id }
    }

    /// Adds one vote, computed from the last fetched count like the old code.
    func vote(forPolicy id: String) async {

        guard let index = policies.firstIndex(where: { $0.id == id }) else { return }
        policies[index].votes += 1

        do {
            try await repository.updateVotes(policyID: id, value: policies[index].votes)
            lastWriteError = nil
        } catch {
            logger.error("Saving vote failed: \(String(describing: error), privacy: .public)")
            lastWriteError = String(describing: error)
        }
    }
}
