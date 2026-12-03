//
//  AppEnvironment+Preview.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

#if DEBUG

import Foundation

extension AppEnvironment {

    /// An environment backed by `FakeFirebaseClient` with sample data, for
    /// SwiftUI previews. Pass `seed` to change or add Firebase nodes, and
    /// `notifications` for the targets that show a badge.
    static func preview(
        seed: [String: Any] = PreviewData.firebase,
        uid: String = PreviewData.uid,
        load: Bool = true,
        notifications: [NotificationTarget] = []
    ) -> AppEnvironment {

        let store = seed.compactMapValues { try? JSONSerialization.data(withJSONObject: $0, options: [.fragmentsAllowed]) }
        let env = AppEnvironment(
            client: FakeFirebaseClient(store: store, uid: uid),
            notificationStore: .inMemory(notifications)
        )
        if load { env.loadAll() }
        return env
    }
}

extension NotificationStore {

    /// A store that keeps nothing outside memory, starting with one current
    /// notification for each of `targets`.
    static func inMemory(_ targets: [NotificationTarget] = []) -> NotificationStore {
        NotificationStore(
            load: { targets.map { NotificationItem(id: "preview-\($0.rawValue)", target: $0, link: nil, expirationDate: nil) } },
            save: { _ in },
            setBadge: { _ in },
            removeDelivered: { _ in },
            savePendingTap: { _ in },
            takePendingTap: { nil }
        )
    }
}

/// Firebase-shaped sample data for previews (same field names as the database).
enum PreviewData {

    static let uid = "preview-uid"

    static var user: [String: Any] {
        [
            "dash_joined_a_policy_hijack_campaign": false,
            "dash_learn_about_problem": true,
            "dash_protest": false,
            "dash_share": false,
            "dash_wrote_a_letter_about_climate": false,
            "dash_wrote_a_letter_about_plastic": false,
            "user_letters_written": 2,
            "user_person_type": 0,
            "hijack_policy_selected": "",
            "signatures_pledged": 0,
            "location_id": ""
        ]
    }

    static var policies: [String: Any] {
        [
            "hijack_policy_01": [
                "description": "Ban single-use plastic bags",
                "summary": "Stores may no longer hand out single-use plastic bags. Reusable bags are sold at cost.",
                "votes": 12
            ],
            "hijack_policy_02": [
                "description": "Plastic-free school lunches",
                "summary": "School cafeterias replace plastic cutlery, cups and wrapping with reusable or compostable options.",
                "votes": 30
            ],
            "hijack_policy_03": [
                "description": "Deposit on drink bottles",
                "summary": "A small refundable deposit on every drink bottle and can, so more of them get recycled.",
                "votes": 7
            ]
        ]
    }

    static var firebase: [String: Any] {
        [
            "\(FirebasePath.users)/\(uid)": user,
            FirebasePath.hijackPolicies: policies,
            FirebasePath.hijackPolicyLocations: [String: Any](),
            FirebasePath.campaigns: [String: Any](),
            FirebasePath.countries: [String: Any](),
            FirebasePath.actions: [String: Any]()
        ]
    }
}

#endif
