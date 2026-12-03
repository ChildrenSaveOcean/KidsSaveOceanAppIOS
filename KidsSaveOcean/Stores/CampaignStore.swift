//
//  CampaignStore.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation
import os

/// Single source of truth for hijack campaigns. Replaces `CampaignViewModel.shared`.
@Observable
@MainActor
final class CampaignStore {

    private(set) var campaigns: [Campaign] = []
    private(set) var loadState: LoadState = .idle
    private(set) var lastWriteError: String?

    @ObservationIgnored private let repository: CampaignRepository
    @ObservationIgnored private var inFlightLoad: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "KidsSaveOcean", category: "CampaignStore")

    init(client: FirebaseClientProtocol) {
        self.repository = CampaignRepository(client: client)
    }

    /// Fetches campaigns. A reload keeps the loaded state (and the old data
    /// if it fails), so screens don't flash a loading overlay; concurrent
    /// callers wait for the load already running.
    func load() async {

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
            campaigns = try await repository.fetchCampaigns()
            loadState = .loaded
        } catch {
            logger.error("Loading campaigns failed: \(String(describing: error), privacy: .public)")
            if !loadState.isLoaded { loadState = .failed(String(describing: error)) }
        }
    }

    func campaign(id: String?) -> Campaign? {
        guard let id else { return nil }
        return campaigns.first { $0.id == id }
    }

    /// Replaces `User.isUserLocationCampaignIsLive()`.
    func isLive(campaignID: String?) -> Bool {
        campaign(id: campaignID)?.live ?? false
    }

    /// Adds to a campaign's collected signatures, updating local state first.
    /// Like the old code, the new total is computed from the last fetched value.
    func addCollectedSignatures(campaignID: String, amount: Int) async {

        let newValue = (campaign(id: campaignID)?.signaturesCollected ?? 0) + amount
        if let index = campaigns.firstIndex(where: { $0.id == campaignID }) {
            campaigns[index].signaturesCollected = newValue
        }

        do {
            try await repository.updateCollectedSignatures(campaignID: campaignID, newValue: newValue)
            lastWriteError = nil
        } catch {
            logger.error("Updating signatures failed: \(String(describing: error), privacy: .public)")
            lastWriteError = String(describing: error)
        }
    }
}
