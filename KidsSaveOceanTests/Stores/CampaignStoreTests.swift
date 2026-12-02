//
//  CampaignStoreTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("CampaignStore")
struct CampaignStoreTests {

    private func seededClient() -> FakeFirebaseClient {
        FakeFirebaseClient(store: ["CAMPAIGNS": Fixtures.data([
            "camp_live": Fixtures.campaignDict(overrides: ["live": true, "signatures_collected": 30]),
            "camp_off": Fixtures.campaignDict(overrides: ["live": false])
        ])])
    }

    @Test("load fills campaigns with their keys as ids")
    func load() async {

        let store = CampaignStore(client: seededClient())
        await store.load()

        #expect(store.loadState == .loaded)
        #expect(Set(store.campaigns.map(\.id)) == ["camp_live", "camp_off"])
    }

    @Test("isLive reflects the campaign's live flag and is false for unknown ids")
    func isLive() async {

        let store = CampaignStore(client: seededClient())
        await store.load()

        #expect(store.isLive(campaignID: "camp_live"))
        #expect(!store.isLive(campaignID: "camp_off"))
        #expect(!store.isLive(campaignID: "nope"))
        #expect(!store.isLive(campaignID: nil))
    }

    @Test("addCollectedSignatures updates local state and writes the new total")
    func addSignatures() async throws {

        let client = seededClient()
        let store = CampaignStore(client: client)
        await store.load()

        await store.addCollectedSignatures(campaignID: "camp_live", amount: 5)

        #expect(store.campaign(id: "camp_live")?.signaturesCollected == 35)
        let data = try #require(await client.rawValue(at: "CAMPAIGNS/camp_live/signatures_collected"))
        #expect(try JSONDecoder().decode(Int.self, from: data) == 35)
    }
}
