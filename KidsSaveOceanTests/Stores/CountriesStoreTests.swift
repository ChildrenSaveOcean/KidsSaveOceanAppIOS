//
//  CountriesStoreTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
import CoreLocation
@testable import KidsSaveOcean

@MainActor
@Suite("CountriesStore")
struct CountriesStoreTests {

    private func seededClient() -> FakeFirebaseClient {
        FakeFirebaseClient(store: [
            "COUNTRIES": Fixtures.data([
                "US": Fixtures.countryDict(overrides: ["letters_written_to_country": 3]),
                "FR": Fixtures.countryDict(overrides: [
                    "country_name": "France", "latitude": 48.8566, "longitude": 2.3522,
                    "letters_written_to_country": 7
                ]),
                "NZ": Fixtures.countryDict(overrides: [
                    "country_name": "New Zealand", "latitude": -41.2865, "longitude": 174.7762
                ])
            ]),
            "ACTIONS": Fixtures.data(["a1": Fixtures.actionDict(overrides: ["action_location": "FR"])])
        ])
    }

    @Test("load merges actions into their countries")
    func loadMergesActions() async throws {

        let store = CountriesStore(client: seededClient())
        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.countries.count == 3)
        #expect(try #require(store.contact(code: "FR")).action != nil)
        #expect(try #require(store.contact(code: "US")).action == nil)
    }

    @Test("leaderboard keeps countries with letters, most first")
    func leaderboard() async {

        let store = CountriesStore(client: seededClient())
        await store.load()

        #expect(store.leaderboard.map(\.code) == ["FR", "US"])
    }

    @Test("userCountry picks the nearest capital, else the region code")
    func userCountry() async {

        let store = CountriesStore(client: seededClient())
        await store.load()

        let nearParis = CLLocation(latitude: 48.0, longitude: 2.0)
        #expect(store.userCountry(near: nearParis, regionCode: "US")?.code == "FR")
        #expect(store.userCountry(near: nil, regionCode: "NZ")?.code == "NZ")
        #expect(store.userCountry(near: nil, regionCode: "XX") == nil)
    }

    @Test("recordLetter writes the incremented count")
    func recordLetter() async throws {

        let client = seededClient()
        let store = CountriesStore(client: client)
        await store.load()

        await store.recordLetter(forCountry: "US")

        #expect(store.contact(code: "US")?.lettersWritten == 4)
        let data = try #require(await client.rawValue(at: "COUNTRIES/US"))
        let saved = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        #expect(saved?["letters_written_to_country"] as? Int == 4)
    }

    @Test("a refresh after loading stays loaded")
    func refreshStaysLoaded() async {

        let store = CountriesStore(client: seededClient())
        await store.load()
        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.countries.count == 3)
    }

    @Test("a refresh keeps the loaded state and data while its request is in flight")
    func refreshInFlightStaysLoaded() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CountriesStore(client: client)
        await store.load()
        await client.hold()

        let refresh = Task { await store.load() }
        await client.waitForReads(at: "COUNTRIES", count: 2)
        #expect(store.loadState == .loaded)
        #expect(store.countries.count == 3)

        await client.release()
        await refresh.value
        #expect(store.loadState == .loaded)
    }

    @Test("a failed refresh keeps the loaded state and the old data")
    func failedRefreshKeepsData() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CountriesStore(client: client)
        await store.load()
        await client.failReads()

        await store.load()

        #expect(store.loadState == .loaded)
        #expect(store.countries.count == 3)
    }

    @Test("concurrent loads share one request and all callers get its data")
    func concurrentLoadsShareRequest() async {

        let client = GatedFirebaseClient(base: seededClient())
        let store = CountriesStore(client: client)
        await client.hold()

        let first = Task { await store.load(); return store.countries.count }
        await client.waitForReads(at: "COUNTRIES")
        #expect(store.loadState == .loading)
        let second = Task { await store.load(); return store.countries.count }
        await Task.yield()   // let `second` reach the shared in-flight load

        await client.release()
        #expect(await first.value == 3)
        #expect(await second.value == 3)
        #expect(await client.readCount(at: "COUNTRIES") == 1)
        #expect(await client.readCount(at: "ACTIONS") == 1)
    }
}
