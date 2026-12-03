//
//  NotificationStore.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation

/// The push notifications the app still shows badges for, and what a tapped
/// notification opens. Replaces the `NotificationController` singleton:
/// views read `isActive(_:)` (and update when a notification arrives or
/// expires), screens `clear(_:)` what they show, and taps go to the router.
@Observable
@MainActor
final class NotificationStore {

    private(set) var items: [NotificationItem]

    /// The app's router once the tabs are on screen.
    @ObservationIgnored weak var router: Router?

    /// Bumped when a notification's time to live ends, so badges re-check the
    /// time even if the clock says it hasn't quite expired yet.
    private var expiryRevision = 0

    @ObservationIgnored private let save: ([NotificationItem]) -> Void
    @ObservationIgnored private let setBadge: (Int) -> Void
    @ObservationIgnored private let removeDelivered: (String) -> Void
    @ObservationIgnored private let savePendingTap: (NotificationItem) -> Void
    @ObservationIgnored private let takePendingTap: () -> NotificationItem?
    @ObservationIgnored private let now: () -> Date

    init(
        load: () -> [NotificationItem] = UserDefaultsHelper.getNotifications,
        save: @escaping ([NotificationItem]) -> Void = UserDefaultsHelper.saveNotifications,
        setBadge: @escaping (Int) -> Void = NotificationCenterBridge.setBadgeCount,
        removeDelivered: @escaping (String) -> Void = NotificationCenterBridge.removeDelivered,
        savePendingTap: @escaping (NotificationItem) -> Void = { UserDefaultsHelper.forceShowingNotificationItem = $0 },
        takePendingTap: @escaping () -> NotificationItem? = { UserDefaultsHelper.forceShowingNotificationItem },
        now: @escaping () -> Date = Date.init
    ) {
        self.items = load()
        self.save = save
        self.setBadge = setBadge
        self.removeDelivered = removeDelivered
        self.savePendingTap = savePendingTap
        self.takePendingTap = takePendingTap
        self.now = now
    }

    // MARK: Reading

    /// Whether `target` has a notification that hasn't expired.
    func isActive(_ target: NotificationTarget) -> Bool {
        _ = expiryRevision
        let date = now()
        return items.contains { $0.target == target && $0.isCurrent(at: date) }
    }

    // MARK: Receiving

    /// Records a delivered notification. A repeat of one already recorded is
    /// ignored; a new one replaces any earlier one for the same target.
    @discardableResult
    func receive(_ payload: NotificationPayload) -> NotificationItem? {

        removeDelivered(payload.messageID)
        guard !items.contains(where: { $0.id == payload.messageID }) else { return nil }

        items.removeAll { $0.target == payload.target }
        let item = NotificationItem(
            id: payload.messageID,
            target: payload.target,
            link: payload.link,
            expirationDate: payload.timeToLive.map { now().addingTimeInterval($0) }
        )
        items.append(item)
        persist()

        if let timeToLive = payload.timeToLive {
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(timeToLive))
                guard let self else { return }
                // Drops it from storage and the app icon badge too.
                self.removeExpired()
                self.expiryRevision += 1
            }
        }
        router?.refreshSelectedTab()
        return item
    }

    // MARK: Seeing

    /// Marks `targets` as seen: their badges go away.
    func clear(_ targets: [NotificationTarget]) {
        guard items.contains(where: { targets.contains($0.target) }) else { return }
        items.removeAll { targets.contains($0.target) }
        persist()
    }

    /// Drops notifications that have expired (a screen re-reading its badges).
    func removeExpired() {
        let date = now()
        guard items.contains(where: { !$0.isCurrent(at: date) }) else { return }
        items.removeAll { !$0.isCurrent(at: date) }
        persist()
    }

    // MARK: Tapping

    /// A tapped notification: recorded if it wasn't yet, then opened.
    func tapped(_ payload: NotificationPayload) {
        guard let item = items.first(where: { $0.id == payload.messageID }) ?? receive(payload) else { return }
        open(item)
    }

    /// Opens what `item` points to, or keeps it until the tabs are on screen.
    func open(_ item: NotificationItem) {
        if let router {
            router.open(item)
        } else {
            savePendingTap(item)
        }
    }

    /// Opens a notification tapped before the tabs existed, if there is one.
    func openPendingTap() {
        guard router != nil, let item = takePendingTap() else { return }
        open(item)
    }

    // MARK: Private

    private func persist() {
        save(items)
        setBadge(items.count)
    }
}
