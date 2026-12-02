//
//  NotificationPayload.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

/// The fields the app reads from a push notification's `userInfo`, copied
/// out so they can cross to the main actor (`userInfo` isn't `Sendable`).
struct NotificationPayload: Sendable, Equatable {

    static let messageIDKey = "gcm.message_id"
    /// Data key the FCM HTTP v1 script sends (`gcm.*` keys are reserved there).
    static let timeToLiveDataKey = "time_to_live"
    static let timeToLiveKey = "gcm.notification.time_to_live"

    let messageID: String
    let target: NotificationTarget
    let link: String
    /// Seconds the notification stays current; nil when it never expires.
    let timeToLive: TimeInterval?

    /// Nil for anything that isn't an FCM message (no message id).
    init?(userInfo: [AnyHashable: Any]) {

        guard let messageID = userInfo[Self.messageIDKey] as? String else { return nil }
        self.messageID = messageID
        target = NotificationTarget.getTargetFromString(userInfo["target"] as? String)
        link = userInfo["link"] as? String ?? ""

        let seconds = (userInfo[Self.timeToLiveDataKey] ?? userInfo[Self.timeToLiveKey]) as? String
        if let seconds, let value = Int(seconds), value > 0 {
            timeToLive = TimeInterval(value)
        } else {
            timeToLive = nil
        }
    }

    init(messageID: String, target: NotificationTarget, link: String = "", timeToLive: TimeInterval? = nil) {
        self.messageID = messageID
        self.target = target
        self.link = link
        self.timeToLive = timeToLive
    }
}
