//
//  CampaignRepository.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/3/26.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

// MARK: - CampaignRepository (node CAMPAIGNS)

struct CampaignRepository: Sendable {

    let client: FirebaseClientProtocol

    func fetchCampaigns() async throws -> [Campaign] {

        guard let data = try await client.value(at: FirebasePath.campaigns) else { return [] }

        return try FirebaseCoding
            .decodeCollection(Campaign.self, from: data, path: FirebasePath.campaigns)
            .map { key, campaign in
                var campaign = campaign
                campaign.id = key
                return campaign
            }
    }

    func updateCollectedSignatures(campaignID: String, newValue: Int) async throws {

        let path = "\(FirebasePath.campaigns)/\(campaignID)/signatures_collected"
        let data = try FirebaseCoding.encode(newValue, path: path)
        try await client.setValue(data, at: path)
    }
}
