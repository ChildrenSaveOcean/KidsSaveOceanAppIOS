//
//  NotificationItem.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/20/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation

/// A received push notification the app still shows a badge for. Stored as
/// JSON in `UserDefaults` with the same keys the old class used.
struct NotificationItem: Codable, Sendable, Hashable {

    enum CodingKeys: String, CodingKey {
        case target, expirationDate, link, id
    }

    var id: String
    var target: NotificationTarget
    var link: String?
    var expirationDate: Date?

    init(id: String, target: NotificationTarget, link: String?, expirationDate: Date?) {
        self.id = id
        self.target = target
        self.link = link
        self.expirationDate = expirationDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        // A target a newer build sent is kept as `.unknown`, not dropped.
        target = NotificationTarget.getTargetFromString(try container.decodeIfPresent(String.self, forKey: .target))
        link = try container.decodeIfPresent(String.self, forKey: .link)
        expirationDate = try container.decodeIfPresent(Date.self, forKey: .expirationDate)
    }

    /// Whether the notification still counts at `date` (no expiry: always).
    func isCurrent(at date: Date) -> Bool {
        guard let expirationDate else { return true }
        return date < expirationDate
    }
}
