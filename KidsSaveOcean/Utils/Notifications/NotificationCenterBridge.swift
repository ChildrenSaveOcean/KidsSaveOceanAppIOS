//
//  NotificationCenterBridge.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import UserNotifications

/// The `UNUserNotificationCenter` side of notifications: authorization, the
/// delegate (banners in the foreground, taps), delivered notifications and
/// the app badge. Copies each `userInfo` into a `NotificationPayload` and
/// hands it to the main-actor `NotificationStore`.
final class NotificationCenterBridge: NSObject, UNUserNotificationCenterDelegate, Sendable {

    private let store: NotificationStore

    init(store: NotificationStore) {
        self.store = store
    }

    /// Becomes the notification center's delegate and asks for permission.
    func start() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        Task {
            do {
                _ = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            } catch {
                print(error.localizedDescription)
            }
        }
    }

    /// Records notifications still in Notification Center (delivered while
    /// the app wasn't running, or not opened from).
    func receiveDelivered() async {
        let payloads = await UNUserNotificationCenter.current().deliveredNotifications()
            .compactMap { NotificationPayload(userInfo: $0.request.content.userInfo) }
        await MainActor.run {
            for payload in payloads { store.receive(payload) }
        }
    }

    // MARK: UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        guard let payload = NotificationPayload(userInfo: response.notification.request.content.userInfo) else { return }
        await MainActor.run { store.tapped(payload) }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .badge, .sound]
    }

    // MARK: Helpers for the store

    static func setBadgeCount(_ count: Int) {
        Task { try? await UNUserNotificationCenter.current().setBadgeCount(count) }
    }

    /// Removes the notification with FCM message id `messageID` from
    /// Notification Center, once it has been recorded.
    static func removeDelivered(_ messageID: String) {
        Task {
            let center = UNUserNotificationCenter.current()
            let identifiers = await center.deliveredNotifications()
                .filter { $0.request.content.userInfo[NotificationPayload.messageIDKey] as? String == messageID }
                .map(\.request.identifier)
            if !identifiers.isEmpty {
                center.removeDeliveredNotifications(withIdentifiers: identifiers)
            }
        }
    }
}
