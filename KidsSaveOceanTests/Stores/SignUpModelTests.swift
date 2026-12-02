//
//  SignUpModelTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("SignUpModel")
struct SignUpModelTests {

    private struct Harness {
        let client: FakeFirebaseClient
        let userStore: UserStore
        let campaignStore: CampaignStore
        let model: SignUpModel
    }

    /// Locations: California (live campaign), Oregon (campaign, not live),
    /// Washington (no campaign).
    private func makeHarness(user overrides: [String: Any] = [:], deviceCountry: String? = nil) async -> Harness {

        let client = FakeFirebaseClient(store: [
            "USERS/test-uid": Fixtures.data(Fixtures.userDict(overrides: overrides)),
            "HIJACK_POLICY_LOCATIONS": Fixtures.data([
                "loc_ca": Fixtures.hijackLocationDict(overrides: ["location": "California"]),
                "loc_or": Fixtures.hijackLocationDict(overrides: ["location": "Oregon"]),
                "loc_wa": Fixtures.hijackLocationDict(overrides: ["location": "Washington"])
            ]),
            "HIJACK_POLICIES": Fixtures.data(["hijack_policy_01": Fixtures.hijackPolicyDict()]),
            "CAMPAIGNS": Fixtures.data([
                "camp_ca": Fixtures.campaignDict(overrides: ["location_id": "loc_ca", "live": true, "signatures_collected": 30]),
                "camp_or": Fixtures.campaignDict(overrides: ["location_id": "loc_or", "live": false])
            ])
        ])
        let userStore = UserStore(client: client, persistLocally: { _ in })
        let campaignStore = CampaignStore(client: client)
        let policyStore = PolicyStore(client: client)
        await userStore.load()
        await campaignStore.load()
        await policyStore.load()

        let model = SignUpModel(userStore: userStore, campaignStore: campaignStore,
                                policyStore: policyStore, deviceCountryName: deviceCountry)
        model.refresh()
        return Harness(client: client, userStore: userStore, campaignStore: campaignStore, model: model)
    }

    @Test("without a location the first location is selected and can be chosen")
    func freshUser() async {

        let model = await makeHarness().model

        #expect(model.locations.map(\.location) == ["California", "Oregon", "Washington"])
        #expect(model.selectedLocationID == "loc_ca")
        #expect(model.canChooseLocation)
        #expect(!model.hasChosenLocation)
        #expect(!model.isUserCampaignLive)
    }

    @Test("the live message follows the picker while the user's campaign isn't live")
    func liveMessageFollowsPicker() async {

        let model = await makeHarness().model

        #expect(model.liveStateMessage == "Your location is live: California")
        #expect(model.canAddCollectedSignatures)

        model.selectedLocationID = "loc_or"
        #expect(model.liveStateMessage == "Live Campaigns: None - still building")
        #expect(!model.canAddCollectedSignatures)
    }

    @Test("a location that isn't the device's country asks first, then confirms")
    func confirmationForOtherCountry() async {

        let model = await makeHarness(deviceCountry: "USA").model

        model.chooseLocationTapped()
        #expect(model.confirmation == .isThisYourLocation)

        model.confirmIsYourLocation()
        #expect(model.confirmation == .chooseThisLocation)
    }

    @Test("a location matching the device's country skips the first question")
    func confirmationForOwnCountry() async {

        let model = await makeHarness(deviceCountry: "California").model

        model.chooseLocationTapped()
        #expect(model.confirmation == .chooseThisLocation)
    }

    @Test("confirming a location with a campaign joins it")
    func joinCampaign() async {

        let harness = await makeHarness()
        harness.model.confirmChooseLocation()

        #expect(harness.userStore.user.locationId == "loc_ca")
        #expect(harness.userStore.user.campaign == UserCampaign(id: "camp_ca", signaturesCollected: 0))
        #expect(harness.model.isUserCampaignLive)
        #expect(harness.model.hasChosenLocation)
        #expect(!harness.model.canChooseLocation)
        #expect(harness.model.confirmation == nil)
    }

    @Test("confirming a location without a campaign only records the location")
    func selectLocationWithoutCampaign() async {

        let harness = await makeHarness()
        harness.model.selectedLocationID = "loc_wa"
        harness.model.confirmChooseLocation()

        #expect(harness.userStore.user.locationId == "loc_wa")
        #expect(harness.userStore.user.campaign == nil)
        #expect(!harness.model.isUserCampaignLive)
        #expect(harness.model.selectedLocationID == "loc_wa")
    }

    @Test("refresh selects the user's location and fills the planned draft")
    func refreshUsesUserData() async {

        let model = await makeHarness(user: ["location_id": "loc_or", "signatures_pledged": 25]).model

        #expect(model.selectedLocationID == "loc_or")
        #expect(model.plannedSignaturesText == "25")
        #expect(!model.canChooseLocation)
    }

    @Test("Update saves the planned signatures; non-numbers save as 0")
    func savePlanned() async {

        let harness = await makeHarness(user: ["location_id": "loc_or"])

        harness.model.plannedSignaturesText = "42"
        harness.model.savePlannedSignatures()
        #expect(harness.userStore.user.signaturesPledged == 42)

        harness.model.plannedSignaturesText = "abc"
        harness.model.savePlannedSignatures()
        #expect(harness.userStore.user.signaturesPledged == 0)
        #expect(harness.model.savedSignaturesCount == 2)
    }

    @Test("Add updates the user's tally and the campaign total, then clears the field")
    func addCollected() async throws {

        let harness = await makeHarness(user: [
            "location_id": "loc_ca",
            "campaign": Fixtures.userCampaignDict(overrides: ["campaign_id": "camp_ca", "signatures_collected": 3])
        ])

        harness.model.newCollectedText = "5"
        let campaignWrite = try #require(harness.model.addCollectedSignatures())

        #expect(harness.model.newCollectedText.isEmpty)
        #expect(harness.userStore.user.campaign?.signaturesCollected == 8)
        #expect(harness.model.userTotalCollected == 8)

        await campaignWrite.value
        #expect(harness.campaignStore.campaign(id: "camp_ca")?.signaturesCollected == 35)
        let data = try #require(await harness.client.rawValue(at: "CAMPAIGNS/camp_ca/signatures_collected"))
        #expect(try JSONDecoder().decode(Int.self, from: data) == 35)
    }

    @Test("Add ignores negative or non-numeric input and only clears the field")
    func addCollectedInvalid() async {

        let harness = await makeHarness(user: [
            "location_id": "loc_ca",
            "campaign": Fixtures.userCampaignDict(overrides: ["campaign_id": "camp_ca", "signatures_collected": 3])
        ])

        for input in ["-2", "lots", ""] {
            harness.model.newCollectedText = input
            #expect(harness.model.addCollectedSignatures() == nil)
            #expect(harness.model.newCollectedText.isEmpty)
        }
        #expect(harness.userStore.user.campaign?.signaturesCollected == 3)
        #expect(harness.model.savedSignaturesCount == 0)
    }

    @Test("deviceCountryName shortens United States to USA")
    func deviceCountryName() {

        #expect(SignUpModel.deviceCountryName(locale: Locale(identifier: "en_US")) == "USA")
        #expect(SignUpModel.deviceCountryName(locale: Locale(identifier: "en_GB")) == "United Kingdom")
        #expect(SignUpModel.deviceCountryName(locale: Locale(identifier: "en")) == nil)
    }
}
