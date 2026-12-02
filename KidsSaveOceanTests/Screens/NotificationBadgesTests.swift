//
//  NotificationBadgesTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@MainActor
@Suite("NotificationBadges")
struct NotificationBadgesTests {

    /// A fake notification store: `pending` targets are current.
    private final class FakeNotifications {
        var pending: Set<NotificationTarget>
        var cleared: [[NotificationTarget]] = []

        init(_ pending: Set<NotificationTarget>) { self.pending = pending }

        @MainActor
        func makeBadges() -> NotificationBadges {
            NotificationBadges(
                isActual: { self.pending.contains($0) },
                clearStored: { targets in
                    self.cleared.append(targets)
                    self.pending.subtract(targets)
                }
            )
        }
    }

    @Test("refresh shows only current targets and clears the stale ones")
    func refresh() {

        let store = FakeNotifications([.actionAlert])
        let badges = store.makeBadges()

        badges.refresh([.actionAlert, .newHighScore])

        #expect(badges.isActive(.actionAlert))
        #expect(!badges.isActive(.newHighScore))
        #expect(store.cleared == [[.newHighScore]])
    }

    @Test("refresh with everything current clears nothing")
    func refreshAllCurrent() {

        let store = FakeNotifications([.newsAndMedia, .policyChange])
        let badges = store.makeBadges()

        badges.refresh([.newsAndMedia, .policyChange])

        #expect(badges.active == [.newsAndMedia, .policyChange])
        #expect(store.cleared.isEmpty)
    }

    @Test("clear marks targets seen in the store and hides their badge")
    func clear() {

        let store = FakeNotifications([.newHighScore, .actionAlert])
        let badges = store.makeBadges()
        badges.refresh([.newHighScore, .actionAlert])

        badges.clear([.newHighScore])

        #expect(!badges.isActive(.newHighScore))
        #expect(badges.isActive(.actionAlert))
        #expect(store.pending == [.actionAlert])
    }

    @Test("Home badges the news card for news or a policy change")
    func homeBadgeTargets() {

        #expect(HomeItem.news.badgeTargets == [.newsAndMedia, .policyChange])
        #expect(HomeItem.dashboard.badgeTargets == [.actionAlert])
        #expect(HomeItem.map.badgeTargets == [.newHighScore])
        #expect(HomeItem.letters.badgeTargets.isEmpty)
        #expect(Set(HomeItem.allBadgeTargets) == [.newsAndMedia, .policyChange, .actionAlert, .newHighScore])
    }
}
