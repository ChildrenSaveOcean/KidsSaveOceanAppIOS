//
//  UserCampaignTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("UserCampaign model")
struct UserCampaignTests {

    @Test("round-trips through Firebase field names")
    func roundTrip() throws {

        let campaign = try #require(UserCampaign(with: Fixtures.userCampaignDict(overrides: [
            "campaign_id": "camp_77",
            "signatures_collected": 25
        ])))
        #expect(campaign.id == "camp_77")
        #expect(campaign.signaturesCollected == 25)

        let encoded = try #require(campaign.dictionaryRepresentation)
        #expect(encoded["campaign_id"] as? String == "camp_77")
        #expect(encoded["signatures_collected"] as? Int == 25)
    }
}
