//
//  Fixtures.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
@testable import KidsSaveOcean

enum Fixtures {

    // MARK: - Dictionaries (Firebase-shaped)

    static func userDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "dash_joined_a_policy_hijack_campaign": false,
            "dash_learn_about_problem": false,
            "dash_protest": false,
            "dash_share": false,
            "dash_wrote_a_letter_about_climate": false,
            "dash_wrote_a_letter_about_plastic": false,
            "user_letters_written": 0,
            "user_person_type": 0,
            "hijack_policy_selected": "",
            "signatures_pledged": 0,
            "location_id": ""
        ], overrides)
    }

    static func userCampaignDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "campaign_id": "camp_1",
            "signatures_collected": 0
        ], overrides)
    }

    static func actionDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "action_description": "Write a letter",
            "action_link": "https://example.com/action",
            "action_location": "US"
        ], overrides)
    }

    static func countryDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "country_name": "United States",
            "country_address": "1600 Pennsylvania Ave",
            "longitude": -77.0365,
            "latitude": 38.8977,
            "country_number": 5,
            "country_head_of_state_title": "President",
            "letters_written_to_country": 0
        ], overrides)
    }

    static func hijackPolicyDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "description": "Ban single-use plastics",
            "summary": "Short summary",
            "votes": 0
        ], overrides)
    }

    static func hijackLocationDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "location": "California"
        ], overrides)
    }

    static func campaignDict(overrides: [String: Any] = [:]) -> [String: Any] {
        merge([
            "hijack_policy": "hijack_policy_02",
            "signatures_collected": 0,
            "signatures_required": 100,
            "location_id": "loc_1",
            "live": true
        ], overrides)
    }

    // MARK: - Model instances

    static func user(overrides: [String: Any] = [:]) -> User {

        // swiftlint:disable:next force_unwrapping
        User(with: userDict(overrides: overrides))!
    }

    static func country(code: String = "US", overrides: [String: Any] = [:]) -> CountryContact {

        // swiftlint:disable:next force_unwrapping
        let contact = CountryContact(with: countryDict(overrides: overrides))!
        contact.code = code
        return contact
    }

    // MARK: - Helpers

    /// JSON `Data` for seeding `FakeFirebaseClient` at a path.
    static func data(_ object: Any) -> Data {

        // swiftlint:disable:next force_try
        try! JSONSerialization.data(withJSONObject: object, options: [.fragmentsAllowed])
    }

    private static func merge(_ base: [String: Any], _ overrides: [String: Any]) -> [String: Any] {
        base.merging(overrides) { _, new in new }
    }
}
