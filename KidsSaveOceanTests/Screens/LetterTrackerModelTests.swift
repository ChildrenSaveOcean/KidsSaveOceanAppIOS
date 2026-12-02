//
//  LetterTrackerModelTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
import CoreLocation
@testable import KidsSaveOcean

@MainActor
@Suite("LetterTrackerModel")
struct LetterTrackerModelTests {

    private struct Harness {
        let client: FakeFirebaseClient
        let countriesStore: CountriesStore
        let userStore: UserStore
        let model: LetterTrackerModel
    }

    /// France (Paris), New Zealand (Wellington) and the United States.
    private func makeHarness(load: Bool = true) async -> Harness {

        let client = FakeFirebaseClient(store: [
            "USERS/test-uid": Fixtures.data(Fixtures.userDict(overrides: ["user_letters_written": 2])),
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
            "ACTIONS": Fixtures.data(["a1": Fixtures.actionDict()])
        ])
        let countriesStore = CountriesStore(client: client)
        let userStore = UserStore(client: client, persistLocally: { _ in })
        if load {
            await countriesStore.load()
            await userStore.load()
        }
        let model = LetterTrackerModel(countriesStore: countriesStore, userStore: userStore)
        return Harness(client: client, countriesStore: countriesStore, userStore: userStore, model: model)
    }

    @Test("countries are listed by name")
    func countriesByName() async {

        let model = await makeHarness().model

        #expect(model.countries.map(\.name) == ["France", "New Zealand", "United States"])
    }

    @Test("preselect picks the country nearest to the user")
    func preselectNearest() async {

        let model = await makeHarness().model

        model.preselect(near: CLLocation(latitude: -36.85, longitude: 174.76), regionCode: "US")

        #expect(model.selectedCode == "NZ")
    }

    @Test("preselect falls back to the device region, then to the first country")
    func preselectFallbacks() async {

        let byRegion = await makeHarness().model
        byRegion.preselect(near: nil, regionCode: "FR")
        #expect(byRegion.selectedCode == "FR")

        let byFirst = await makeHarness().model
        byFirst.preselect(near: nil, regionCode: "ZZ")
        #expect(byFirst.selectedCode == "FR")
    }

    @Test("preselect keeps a choice the user made")
    func preselectKeepsChoice() async {

        let model = await makeHarness().model
        model.selectedCode = "US"

        model.preselect(near: nil, regionCode: "FR")

        #expect(model.selectedCode == "US")
    }

    @Test("before countries load nothing can be submitted")
    func cannotSubmitWithoutCountries() async {

        let model = await makeHarness(load: false).model
        model.preselect(near: nil, regionCode: "FR")

        model.submitTapped()

        #expect(!model.canSubmit)
        #expect(model.step == nil)
    }

    @Test("confirming records the letter for the country, finishing counts it for the user")
    func recordFlow() async throws {

        let harness = await makeHarness()
        harness.model.selectedCode = "FR"

        harness.model.submitTapped()
        #expect(harness.model.step == .confirmMailed)

        let save = try #require(harness.model.confirmMailed())
        #expect(harness.model.step == .recorded)
        await save.value
        #expect(harness.countriesStore.contact(code: "FR")?.lettersWritten == 8)
        #expect(harness.userStore.user.lettersWritten == 2)

        harness.model.finish()
        #expect(harness.model.step == nil)
        #expect(harness.userStore.user.lettersWritten == 3)
    }

    @Test("the region list is sorted by name and has the user's countries")
    func regionList() {

        let regions = RegionList.all(locale: Locale(identifier: "en_US"))

        #expect(regions.map(\.name) == regions.map(\.name).sorted())
        #expect(regions.contains(RegionList.Region(code: "US", name: "United States")))
        #expect(regions.contains { $0.code == "NZ" })
        #expect(!regions.contains { ["UN", "EU", "EZ", "QO", "001"].contains($0.code) })
    }
}
