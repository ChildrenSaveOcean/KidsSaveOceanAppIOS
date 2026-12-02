//
//  NotificationBadges.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// Which push-notification targets a SwiftUI screen should badge right now.
///
/// A bridge to the UIKit-era `NotificationController` until notifications
/// get their own `@MainActor` store (phase 8): the hosting controller calls
/// `refresh(_:)` when the screen appears and from `updateViews()`, and the
/// view reads `isActive(_:)`. Like `NotificationBadgeProtocol`, refreshing
/// also clears stored notifications that are no longer current (expired).
@Observable
@MainActor
final class NotificationBadges {

    private(set) var active: Set<NotificationTarget> = []

    @ObservationIgnored private let isActual: @MainActor (NotificationTarget) -> Bool
    @ObservationIgnored private let clearStored: @MainActor ([NotificationTarget]) -> Void

    init(
        isActual: @escaping @MainActor (NotificationTarget) -> Bool = {
            NotificationController.shared.getNotificationStatusForTarget($0)
        },
        clearStored: @escaping @MainActor ([NotificationTarget]) -> Void = {
            NotificationController.shared.clearNotificationsWithTargets($0)
        }
    ) {
        self.isActual = isActual
        self.clearStored = clearStored
    }

    func isActive(_ target: NotificationTarget) -> Bool {
        active.contains(target)
    }

    /// Re-reads `targets`; targets that are no longer current are cleared.
    func refresh(_ targets: [NotificationTarget]) {

        let current = targets.filter(isActual)
        let stale = targets.filter { !current.contains($0) }
        if !stale.isEmpty { clearStored(stale) }
        active = Set(current)
    }

    /// Marks `targets` as seen.
    func clear(_ targets: [NotificationTarget]) {
        clearStored(targets)
        active.subtract(targets)
    }
}

/// The small red "1" badge the UIKit cells added for a pending notification.
struct NotificationBadgeDot: View {

    var body: some View {
        Text(verbatim: "1")
            .font(.system(size: 13, weight: .regular))
            .foregroundStyle(.white)
            .frame(width: 20, height: 20)
            .background(Color.red, in: .circle)
            .accessibilityLabel("New")
    }
}
