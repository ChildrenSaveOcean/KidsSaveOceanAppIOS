//
//  LiveCampaignStatusTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("LiveCampaignStatus")
struct LiveCampaignStatusTests {

    /// California has a live campaign, Oregon one that isn't live.
    private func makeStores() async -> (CampaignStore, PolicyStore) {

        let client = FakeFirebaseClient(store: [
            "HIJACK_POLICY_LOCATIONS": Fixtures.data([
                "loc_ca": Fixtures.hijackLocationDict(overrides: ["location": "California"]),
                "loc_or": Fixtures.hijackLocationDict(overrides: ["location": "Oregon"])
            ]),
            "HIJACK_POLICIES": Fixtures.data([
                "hijack_policy_02": Fixtures.hijackPolicyDict(overrides: ["description": "Plastic-free school lunches"])
            ]),
            "CAMPAIGNS": Fixtures.data([
                "camp_ca": Fixtures.campaignDict(overrides: [
                    "location_id": "loc_ca", "live": true,
                    "signatures_collected": 230, "signatures_required": 1000
                ]),
                "camp_or": Fixtures.campaignDict(overrides: ["location_id": "loc_or", "live": false])
            ])
        ])
        let campaignStore = CampaignStore(client: client)
        let policyStore = PolicyStore(client: client)
        await campaignStore.load()
        await policyStore.load()
        return (campaignStore, policyStore)
    }

    @Test("a live campaign shows its policy, location and both sets of numbers")
    func live() async {

        let (campaignStore, policyStore) = await makeStores()
        let user = Fixtures.user(overrides: [
            "signatures_pledged": 40,
            "campaign": ["campaign_id": "camp_ca", "signatures_collected": 12]
        ])

        let status = LiveCampaignStatus(user: user, campaignStore: campaignStore, policyStore: policyStore)

        #expect(status?.policy == "Plastic-free school lunches")
        #expect(status?.location == "California")
        #expect(status?.signaturesRequired == 1000)
        #expect(status?.signaturesCollected == 230)
        #expect(status?.userPlanned == 40)
        #expect(status?.userCollected == 12)
    }

    @Test("no campaign, an unknown one or one that isn't live shows the not-live page")
    func notLive() async {

        let (campaignStore, policyStore) = await makeStores()
        let users = [
            Fixtures.user(),
            Fixtures.user(overrides: ["campaign": ["campaign_id": "camp_or", "signatures_collected": 0]]),
            Fixtures.user(overrides: ["campaign": ["campaign_id": "camp_xx", "signatures_collected": 0]])
        ]

        for user in users {
            #expect(LiveCampaignStatus(user: user, campaignStore: campaignStore, policyStore: policyStore) == nil)
        }
    }
}
