//
//  OnboardingModelTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@MainActor
@Suite("OnboardingModel")
struct OnboardingModelTests {

    private final class Calls {
        var markedShown = 0
        var shownApp = 0
    }

    private func makeModel() async -> (OnboardingModel, UserStore, Calls) {
        let client = FakeFirebaseClient(store: [
            "USERS/test-uid": Fixtures.data(Fixtures.userDict())
        ])
        let store = UserStore(client: client, persistLocally: { _ in })
        await store.load()
        let calls = Calls()
        let model = OnboardingModel(userStore: store,
                                    markShown: { calls.markedShown += 1 },
                                    showApp: { calls.shownApp += 1 })
        return (model, store, calls)
    }

    @Test("START opens Who I am, a card opens its video and Back closes it")
    func navigation() async {

        let (model, _, _) = await makeModel()

        #expect(!model.isChoosingUserType)
        model.start()
        #expect(model.isChoosingUserType)
        model.openVideo(for: .teacher)
        #expect(model.videoUserType == .teacher)
        model.closeVideo()
        #expect(model.videoUserType == nil)
    }

    @Test("finishing remembers onboarding, saves the user type and shows the app")
    func finish() async {

        let (model, store, calls) = await makeModel()

        model.openVideo(for: .other)
        model.finish()

        #expect(calls.markedShown == 1)
        #expect(calls.shownApp == 1)
        #expect(store.user.userType == .other)
    }

    @Test("students get the youth intro, everyone else the general video")
    func videos() {
        #expect(OnboardingModel.videoURL(for: .student) == Configuration.ServerPath.fatechangeryouthintro.string)
        #expect(OnboardingModel.videoURL(for: .teacher) == Configuration.ServerPath.video_test.string)
        #expect(OnboardingModel.videoURL(for: .other) == Configuration.ServerPath.video_test.string)
    }

    @Test("the cards are student, teacher and supporter, in that order")
    func cards() {
        #expect(OnboardingModel.userTypeCards.map(\.type) == [.student, .teacher, .other])
    }
}
