//
//  NotificationStoreTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("NotificationStore")
struct NotificationStoreTests {

    /// What the store wrote outside itself.
    private final class Spy {
        var saved: [[NotificationItem]] = []
        var badges: [Int] = []
        var removedDelivered: [String] = []
        var pendingTap: NotificationItem?
        var date = Date(timeIntervalSince1970: 1_800_000_000)
    }

    private func makeStore(_ initial: [NotificationItem] = [], spy: Spy) -> NotificationStore {
        NotificationStore(
            load: { initial },
            save: { spy.saved.append($0) },
            setBadge: { spy.badges.append($0) },
            removeDelivered: { spy.removedDelivered.append($0) },
            savePendingTap: { spy.pendingTap = $0 },
            takePendingTap: { defer { spy.pendingTap = nil }; return spy.pendingTap },
            now: { spy.date }
        )
    }

    @Test("a received notification badges its target, is saved in full and sets the app badge")
    func receive() {

        let spy = Spy()
        let store = makeStore([NotificationItem(id: "old", target: .newsAndMedia, link: nil, expirationDate: nil)], spy: spy)

        let item = store.receive(NotificationPayload(messageID: "m1", target: .actionAlert))

        #expect(item?.id == "m1")
        #expect(store.isActive(.actionAlert))
        #expect(store.isActive(.newsAndMedia))
        // The old controller saved only the newest notification.
        #expect(spy.saved.last?.map(\.id) == ["old", "m1"])
        #expect(spy.badges.last == 2)
        #expect(spy.removedDelivered == ["m1"])
    }

    @Test("a repeat is ignored and a new one for the same target replaces the old one")
    func dedupe() {

        let spy = Spy()
        let store = makeStore(spy: spy)

        store.receive(NotificationPayload(messageID: "m1", target: .newHighScore))
        #expect(store.receive(NotificationPayload(messageID: "m1", target: .newHighScore)) == nil)
        store.receive(NotificationPayload(messageID: "m2", target: .newHighScore))

        #expect(store.items.map(\.id) == ["m2"])
    }

    @Test("time to live: active until it expires, then removed when a screen re-reads")
    func expiry() {

        let spy = Spy()
        let store = makeStore(spy: spy)
        store.receive(NotificationPayload(messageID: "m1", target: .actionAlert, timeToLive: 60))

        spy.date += 59
        #expect(store.isActive(.actionAlert))

        spy.date += 2
        #expect(!store.isActive(.actionAlert))
        store.removeExpired()
        #expect(store.items.isEmpty)
    }

    @Test("when the time to live ends, the item leaves storage and the app badge")
    func expiryUpdatesBadge() async throws {

        let spy = Spy()
        let store = makeStore(spy: spy)
        store.receive(NotificationPayload(messageID: "m1", target: .actionAlert, timeToLive: 0.05))
        #expect(spy.badges.last == 1)

        spy.date += 1
        try await Task.sleep(for: .milliseconds(300))

        #expect(store.items.isEmpty)
        #expect(spy.saved.last?.isEmpty == true)
        #expect(spy.badges.last == 0)
    }

    @Test("clearing marks targets seen")
    func clear() {

        let spy = Spy()
        let store = makeStore(spy: spy)
        store.receive(NotificationPayload(messageID: "m1", target: .newsAndMedia))
        store.receive(NotificationPayload(messageID: "m2", target: .policyChange, link: "https://example.com"))

        store.clear([.newsAndMedia])

        #expect(!store.isActive(.newsAndMedia))
        #expect(store.isActive(.policyChange))
        #expect(spy.badges.last == 1)
    }

    @Test("a tap opens through the router, or waits until the tabs are on screen")
    func taps() {

        let spy = Spy()
        let store = makeStore(spy: spy)

        store.tapped(NotificationPayload(messageID: "m1", target: .newHighScore))
        #expect(spy.pendingTap?.id == "m1")

        let router = Router()
        store.router = router
        store.openPendingTap()
        #expect(router.tab == .map)
        #expect(router.mapSegment == .top10)
        #expect(spy.pendingTap == nil)

        store.tapped(NotificationPayload(messageID: "m2", target: .actionAlert))
        #expect(router.presented == .actionAlert)
    }

    @Test("receiving asks the selected tab to re-read its badges")
    func refreshesTab() {

        let spy = Spy()
        let store = makeStore(spy: spy)
        let router = Router()
        store.router = router

        store.receive(NotificationPayload(messageID: "m1", target: .newsAndMedia))

        #expect(router.notificationRefresh == 1)
    }

    @Test("payloads read the FCM keys, either time-to-live key, and skip non-FCM messages")
    func payload() throws {

        let payload = try #require(NotificationPayload(userInfo: [
            "gcm.message_id": "m1", "target": "PolicyChange", "link": "https://example.com", "time_to_live": "30"
        ]))
        #expect(payload == NotificationPayload(messageID: "m1", target: .policyChange, link: "https://example.com", timeToLive: 30))

        let legacy = NotificationPayload(userInfo: ["gcm.message_id": "m2", "gcm.notification.time_to_live": "0", "target": "Nope"])
        #expect(legacy?.timeToLive == nil)
        #expect(legacy?.target == .unknown)

        #expect(NotificationPayload(userInfo: ["target": "ActionAlert"]) == nil)
    }

    @Test("stored notifications keep the old JSON shape, and unknown targets survive")
    func storage() throws {

        let json = Data(#"[{"id":"m1","target":"ActionAlert","link":"x"},{"id":"m2","target":"Future"}]"#.utf8)
        let items = try JSONDecoder().decode([NotificationItem].self, from: json)
        #expect(items.map(\.target) == [.actionAlert, .unknown])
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
