//
//  CampaignRepositoryTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("CampaignRepository")
struct CampaignRepositoryTests {

    @Test("fetchCampaigns injects the Firebase key as id")
    func fetchCampaignsInjectsID() async throws {

        let campaigns: [String: Any] = [
            "camp_1": Fixtures.campaignDict(overrides: [
                "hijack_policy": "hp_1",
                "signatures_collected": 30,
                "signatures_required": 100,
                "location_id": "loc_1",
                "live": true
            ])
        ]
        let client = FakeFirebaseClient(store: ["CAMPAIGNS": Fixtures.data(campaigns)])
        let repo = CampaignRepository(client: client)

        let result = try await repo.fetchCampaigns()
        let camp = try #require(result.first { $0.id == "camp_1" })
        #expect(camp.signaturesCollected == 30)
        #expect(camp.signaturesRequired == 100)
        #expect(camp.live == true)
    }

    @Test("updateCollectedSignatures writes to the signatures_collected child path")
    func updateSignaturesWritesScalar() async throws {

        let client = FakeFirebaseClient()
        let repo = CampaignRepository(client: client)

        try await repo.updateCollectedSignatures(campaignID: "camp_9", newValue: 55)

        let data = try #require(await client.rawValue(at: "CAMPAIGNS/camp_9/signatures_collected"))
        let value = try JSONDecoder().decode(Int.self, from: data)
        #expect(value == 55)
    }
}
