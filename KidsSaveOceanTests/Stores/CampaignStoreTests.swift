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

    @Test("first load is loading while its request is in flight")
    func firstLoadShowsLoading() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CampaignStore(client: client)
        await client.hold()

        let load = Task { await store.load() }
        await client.waitForReads(at: "CAMPAIGNS")
        #expect(store.loadState == .loading)

        await client.release()
        await load.value
        #expect(store.loadState == .loaded)
    }

    @Test("reload keeps the loaded state and data while its request is in flight")
    func reloadStaysLoaded() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CampaignStore(client: client)
        await store.load()
        await client.hold()

        let reload = Task { await store.load() }
        await client.waitForReads(at: "CAMPAIGNS", count: 2)
        #expect(store.loadState == .loaded)
        #expect(store.campaigns.count == 2)

        await client.release()
        await reload.value
        #expect(store.loadState == .loaded)
        #expect(await client.readCount(at: "CAMPAIGNS") == 2)
    }

    @Test("a failed reload keeps the loaded state and the old data")
    func failedReloadKeepsData() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CampaignStore(client: client)
        await store.load()
        await client.failReads()

        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.campaigns.count == 2)
    }

    @Test("concurrent loads share one request and all callers get its data")
    func concurrentLoadsShareRequest() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CampaignStore(client: client)
        await client.hold()

        let first = Task { await store.load(); return store.campaigns.count }
        await client.waitForReads(at: "CAMPAIGNS")
        let second = Task { await store.load(); return store.campaigns.count }
        await Task.yield()   // let `second` reach the shared in-flight load

        #expect(store.campaigns.isEmpty)
        await client.release()
        #expect(await first.value == 2)
        #expect(await second.value == 2)
        #expect(await client.readCount(at: "CAMPAIGNS") == 1)
    }

    @Test("LoadState.combined is failed if any failed, loaded only when all loaded")
    func combinedLoadState() {

        #expect(LoadState.combined(.loaded, .loaded) == .loaded)
        #expect(LoadState.combined(.loaded, .loading) == .loading)
        #expect(LoadState.combined(.idle, .loaded) == .loading)
        #expect(LoadState.combined(.loading, .failed("x")) == .failed("x"))
    }
}
