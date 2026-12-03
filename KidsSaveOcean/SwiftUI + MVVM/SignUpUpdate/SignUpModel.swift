//
//  SignUpModel.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation

/// Screen model for Sign Up & Update: the picker selection and the two
/// signature drafts the user is typing, the two-step location confirmation,
/// and the intents that touch more than one store. Rendering and layout stay
/// in `SignUpUpdateView`; this type knows nothing about UIKit or size classes.
@Observable
@MainActor
final class SignUpModel {

    /// The confirmation alerts shown before a location is locked in.
    enum Confirmation: Equatable {
        /// The picked location doesn't look like the device's country.
        case isThisYourLocation
        /// Last step before joining.
        case chooseThisLocation
    }

    /// Location highlighted in the picker.
    var selectedLocationID: String?
    /// Draft of "Planned Signatures"; saved on Update.
    var plannedSignaturesText = ""
    /// Draft of new "Collected Signatures"; added on Add.
    var newCollectedText = ""
    /// Alert currently shown, if any.
    var confirmation: Confirmation?
    /// Bumped after each saved signature change, for haptic feedback.
    private(set) var savedSignaturesCount = 0

    @ObservationIgnored private let userStore: UserStore
    @ObservationIgnored private let campaignStore: CampaignStore
    @ObservationIgnored private let policyStore: PolicyStore
    @ObservationIgnored private let deviceCountryName: String?
    @ObservationIgnored private var hasFilledDrafts = false

    /// - Parameter deviceCountryName: the device region's country name as the
    ///   locations spell it, or nil when the region is unknown. Defaults to
    ///   `Locale.current`.
    init(
        userStore: UserStore,
        campaignStore: CampaignStore,
        policyStore: PolicyStore,
        deviceCountryName: String? = SignUpModel.deviceCountryName()
    ) {
        self.userStore = userStore
        self.campaignStore = campaignStore
        self.policyStore = policyStore
        self.deviceCountryName = deviceCountryName
    }

    // MARK: Store-derived state

    var locations: [HijackLocation] { policyStore.sortedLocations }

    private var user: User { userStore.user }

    /// The user's own campaign is live: show its numbers instead of the picker.
    var isUserCampaignLive: Bool {
        campaignStore.isLive(campaignID: user.campaign?.id)
    }

    /// The user's own campaign, for the live numbers.
    var userCampaign: Campaign? {
        campaignStore.campaign(id: user.campaign?.id)
    }

    /// The signature rows only appear once the user picked a location.
    var hasChosenLocation: Bool { !user.locationId.isEmpty }

    /// A location can be chosen once, and only when there is one to choose.
    var canChooseLocation: Bool { !hasChosenLocation && !locations.isEmpty }

    var isPickerEnabled: Bool { !locations.isEmpty }

    /// Location the live/not-live message describes: the user's own when their
    /// campaign is live, otherwise the picker's.
    private var describedLocation: HijackLocation? {
        if isUserCampaignLive {
            return policyStore.location(id: user.locationId)
        }
        return selectedLocationID.flatMap(policyStore.location(id:))
    }

    /// Whether the described location has a live campaign.
    var isDescribedLocationLive: Bool {
        guard let location = describedLocation else { return false }
        return campaignAt(locationID: location.id)?.live == true
    }

    /// Red status line under the policy.
    var liveStateMessage: String {
        guard isDescribedLocationLive, let location = describedLocation else {
            return "Live Campaigns: None - still building"
        }
        return "Your location is live: " + location.location
    }

    /// Adding collected signatures only makes sense for a live campaign.
    var canAddCollectedSignatures: Bool { isDescribedLocationLive }

    /// "Your total collected": the user's own tally, 0 while not live.
    var userTotalCollected: Int {
        isUserCampaignLive ? (user.campaign?.signaturesCollected ?? 0) : 0
    }

    // MARK: Lifecycle

    /// Fills the drafts once and keeps the picker selection valid. Call on
    /// appear and whenever the user or the locations change.
    func refresh() {

        if !hasFilledDrafts, userStore.loadState.isLoaded {
            hasFilledDrafts = true
            plannedSignaturesText = String(user.signaturesPledged)
        }

        if hasChosenLocation, policyStore.location(id: user.locationId) != nil {
            selectedLocationID = user.locationId
        } else if selectedLocationID.flatMap(policyStore.location(id:)) == nil {
            selectedLocationID = locations.first?.id
        }
    }

    // MARK: Intents

    /// "Choose location": confirm right away when the location matches the
    /// device's country, otherwise first ask whether it really is theirs.
    func chooseLocationTapped() {

        guard canChooseLocation,
              let location = selectedLocationID.flatMap(policyStore.location(id:)) else { return }

        if let deviceCountryName, location.location == deviceCountryName {
            confirmation = .chooseThisLocation
        } else {
            confirmation = .isThisYourLocation
        }
    }

    /// "YES" on "Are you sure this is your location?".
    func confirmIsYourLocation() {
        confirmation = .chooseThisLocation
    }

    /// "OK" on "Are you sure you want to choose this location?": joins the
    /// location's campaign, or just records the location when it has none.
    func confirmChooseLocation() {

        confirmation = nil
        guard let id = selectedLocationID, policyStore.location(id: id) != nil else { return }

        if let campaign = campaignAt(locationID: id) {
            userStore.joinCampaign(campaign)
        } else {
            userStore.selectLocation(id: id)
        }
        refresh()
    }

    /// "Update" next to Planned Signatures. Non-numbers save as 0, like before.
    func savePlannedSignatures() {
        userStore.pledgeSignatures(Int(plannedSignaturesText) ?? 0)
        savedSignaturesCount += 1
    }

    /// "Add" next to Collected Signatures: adds to the user's tally and the
    /// campaign total. Invalid input or no campaign just clears the field.
    /// Returns the campaign write, for callers that need to await it.
    @discardableResult
    func addCollectedSignatures() -> Task<Void, Never>? {

        defer { newCollectedText = "" }
        guard canAddCollectedSignatures,
              let amount = Int(newCollectedText), amount >= 0,
              let campaignID = user.campaign?.id else { return nil }

        userStore.addCollectedSignatures(amount)
        savedSignaturesCount += 1
        return Task { await campaignStore.addCollectedSignatures(campaignID: campaignID, amount: amount) }
    }

    // MARK: Helpers

    private func campaignAt(locationID: String) -> Campaign? {
        campaignStore.campaigns.first { $0.locationId == locationID }
    }

    /// The device region's name in the current language, with "United States"
    /// shortened to "USA" as the locations spell it.
    nonisolated static func deviceCountryName(locale: Locale = .current) -> String? {

        guard let code = locale.region?.identifier,
              let name = locale.localizedString(forRegionCode: code) else { return nil }
        return name == "United States" ? "USA" : name
    }
}
