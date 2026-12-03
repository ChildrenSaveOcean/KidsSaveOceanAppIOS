//
//  CampaignTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("Campaign model")
struct CampaignTests {

    @Test("round-trips (id injected outside CodingKeys)")
    func roundTrip() throws {

        let campaign = try #require(Campaign(with: Fixtures.campaignDict(overrides: [
            "hijack_policy": "hijack_policy_02",
            "signatures_collected": 30,
            "signatures_required": 100,
            "location_id": "loc_5",
            "live": true
        ])))
        #expect(campaign.hijackPolicy == "hijack_policy_02")
        #expect(campaign.signaturesCollected == 30)
        #expect(campaign.signaturesRequired == 100)
        #expect(campaign.locationId == "loc_5")
        #expect(campaign.live == true)
        #expect(campaign.id == "")

        let encoded = try #require(campaign.dictionaryRepresentation)
        #expect(encoded["hijack_policy"] as? String == "hijack_policy_02")
        #expect(encoded["signatures_collected"] as? Int == 30)
        #expect(encoded["signatures_required"] as? Int == 100)
        #expect(encoded["location_id"] as? String == "loc_5")
        #expect(encoded["live"] as? Bool == true)
    }
}
