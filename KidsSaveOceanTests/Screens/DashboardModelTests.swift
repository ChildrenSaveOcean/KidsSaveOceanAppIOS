//
//  DashboardModelTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
import CoreGraphics
@testable import KidsSaveOcean

@MainActor
@Suite("DashboardModel")
struct DashboardModelTests {

    private func makeStore(user overrides: [String: Any] = [:], load: Bool = true) async -> UserStore {
        let client = FakeFirebaseClient(store: [
            "USERS/test-uid": Fixtures.data(Fixtures.userDict(overrides: overrides))
        ])
        let store = UserStore(client: client, persistLocally: { _ in })
        if load { await store.load() }
        return store
    }

    @Test("the knob sweeps to the first task not done yet")
    func firstIncomplete() async {

        let store = await makeStore(user: [
            "dash_learn_about_problem": true,
            "dash_wrote_a_letter_about_plastic": true
        ])
        let model = DashboardModel(userStore: store)

        #expect(model.firstIncompleteIndex == 2)
    }

    @Test("with every task done the knob goes back to the first one")
    func allDone() async {

        let store = await makeStore(user: [
            "dash_learn_about_problem": true, "dash_wrote_a_letter_about_plastic": true,
            "dash_wrote_a_letter_about_climate": true, "dash_share": true,
            "dash_joined_a_policy_hijack_campaign": true, "dash_protest": true
        ])

        #expect(DashboardModel(userStore: store).firstIncompleteIndex == 0)
    }

    @Test("select moves the knob, remembers where it came from and clicks")
    func select() async {

        var clicks: [Int] = []
        let model = DashboardModel(userStore: await makeStore()) { clicks.append($0) }

        model.select(4)
        model.select(DashboardTask.write_letter_about_plastic)
        model.select(9)

        #expect(model.selectedIndex == 1)
        #expect(model.previousIndex == 4)
        #expect(model.stepsMoved == 3)
        #expect(clicks == [4, 1])
    }

    @Test("I did it! toggles the selected task for the user")
    func toggle() async {

        let store = await makeStore()
        let model = DashboardModel(userStore: store)
        model.select(DashboardTask.share)

        model.toggleSelectedTask()
        #expect(store.user.share)
        #expect(model.isSelectedTaskCompleted)

        model.toggleSelectedTask()
        #expect(!store.user.share)
    }

    @Test("before the user loads, I did it! does nothing")
    func toggleBeforeLoad() async {

        let store = await makeStore(load: false)
        let model = DashboardModel(userStore: store)

        model.toggleSelectedTask()

        #expect(!model.canToggle)
        #expect(!store.user.research)
    }

    @Test("How? leads where the UIKit screen did")
    func howTo() async {

        let model = DashboardModel(userStore: await makeStore())
        let expected: [DashboardModel.HowTo] = [.studentResources, .writeToWhere, .writeToWhere, .share, .policyToolkit, .activist]

        for (index, destination) in expected.enumerated() {
            model.select(index)
            #expect(model.howTo == destination)
        }
    }

    @Test("meter angles match the UIKit needle, the third task sharing the second's")
    func meterAngles() {

        let step = CGFloat.pi / 5
        #expect(DashboardModel.meterAngle(for: 0) == step)
        #expect(DashboardModel.meterAngle(for: 1) == step * 2)
        #expect(DashboardModel.meterAngle(for: 2) == step * 2)
        #expect(DashboardModel.meterAngle(for: 5) == step * 5)
    }

    @Test("a tap on the knob picks the task whose tick is nearest")
    func knobTaps() {

        for index in DashboardModel.tasks.indices {
            let angle = DashboardModel.wheelAngle(for: index)
            #expect(DashboardModel.task(nearestWheelAngle: angle + 0.1) == index)
            #expect(DashboardModel.task(nearestWheelAngle: angle - 2 * .pi) == index)
        }
    }
}
