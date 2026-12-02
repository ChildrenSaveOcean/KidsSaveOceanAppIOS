//
//  RouterTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@MainActor
@Suite("Router")
struct RouterTests {

    @Test("pushes go onto the selected tab's stack; tapping a tab returns it to its root")
    func stacks() {

        let router = Router()
        router.push(.newPolicy)
        router.push(.voteNow)
        #expect(router.paths[.home] == [.newPolicy, .voteNow])

        router.pop()
        #expect(router.paths[.home] == [.newPolicy])

        let refresh = router.notificationRefresh
        router.userSelected(.home)
        #expect(router.paths[.home] == [])
        #expect(router.notificationRefresh == refresh + 1)
    }

    @Test("a link opens on Home and clears its notification target")
    func showLink() {

        let router = Router()
        router.tab = .map
        router.showLink("https://example.com", clearing: .policyChange)

        #expect(router.tab == .home)
        #expect(router.paths[.home] == [.web(.link("https://example.com", clearing: .policyChange))])
        #expect(WebRoute.link("x", clearing: .policyChange).clearedTargets == [.policyChange])
    }

    @Test("recording a letter goes back to the Map's root and asks the Dashboard for the plastic task")
    func finishLetter() {

        let router = Router()
        router.tab = .map
        router.push(.letterTracker)
        router.finishLetter()

        #expect(router.paths[.map] == [])
        #expect(router.tab == .dashboard)
        #expect(router.dashboardTaskRequest == .write_letter_about_plastic)
    }

    @Test("notifications open the screen their target points to")
    func notifications() {

        let router = Router()
        router.open(NotificationItem(id: "1", target: .actionAlert, link: nil, expirationDate: nil))
        #expect(router.tab == .dashboard)
        #expect(router.presented == .actionAlert)

        router.open(NotificationItem(id: "2", target: .newHighScore, link: nil, expirationDate: nil))
        #expect(router.tab == .map)
        #expect(router.mapSegment == .top10)

        router.open(NotificationItem(id: "3", target: .newsAndMedia, link: nil, expirationDate: nil))
        #expect(router.tab == .media)

        router.open(NotificationItem(id: "4", target: .policyChange, link: "https://example.com/p", expirationDate: nil))
        #expect(router.tab == .home)
        #expect(router.paths[.home]?.last == .web(.link("https://example.com/p", clearing: .policyChange)))
    }

    @Test("Activist toolkit switches Resources to the student resources")
    func studentResources() {

        let router = Router()
        router.showStudentResources()
        #expect(router.tab == .resources)
        #expect(router.resourcesURL == Configuration.ServerPath.studentresources.string)
    }
}
