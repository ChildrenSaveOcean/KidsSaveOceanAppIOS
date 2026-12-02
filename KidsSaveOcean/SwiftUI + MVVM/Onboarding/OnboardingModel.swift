//
//  OnboardingModel.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation

/// Screen model for the first-run flow: three intro pages, "Who I am" and
/// the intro video. Finishing remembers that onboarding was shown, saves the
/// user type and hands over to the tab bar.
@Observable
@MainActor
final class OnboardingModel {

    /// The "Who I am" cards, in order.
    struct UserTypeCard: Identifiable {
        let type: UserType
        let imageName: String
        let title: LocalizedStringResource
        let description: LocalizedStringResource
        var id: UserType { type }
    }

    static let userTypeCards: [UserTypeCard] = [
        UserTypeCard(type: .student, imageName: "Skater", title: "I am a Student",
                     description: "Get started on a letter-writing campaign,\nwe’ll show you how!"),
        UserTypeCard(type: .teacher, imageName: "Crab - teacher", title: "I am a Teacher",
                     description: "We have lots of learning materials available to\nhelp you engage students."),
        UserTypeCard(type: .other, imageName: "Turtle - other", title: "I want to support",
                     description: "Not a student or teacher? Your support is the\nbedrock of Fatechanger. Learn more.")
    ]

    /// Whether "Who I am" is on screen (after START).
    var isChoosingUserType = false
    /// The user type whose video is open, if any.
    var videoUserType: UserType?

    @ObservationIgnored private let userStore: UserStore
    @ObservationIgnored private let markShown: () -> Void
    @ObservationIgnored private let showApp: @MainActor () -> Void

    init(userStore: UserStore,
         markShown: @escaping () -> Void = { UserDefaultsHelper.saveOnBoardingHasBeenShown() },
         showApp: @escaping @MainActor () -> Void) {
        self.userStore = userStore
        self.markShown = markShown
        self.showApp = showApp
    }

    /// The intro video: the youth intro for students, the general one for
    /// everyone else (as in `UserTypeVideoViewController`).
    static func videoURL(for userType: UserType) -> String {
        switch userType {
        case .student: Configuration.ServerPath.fatechangeryouthintro.string
        case .teacher, .other: Configuration.ServerPath.video_test.string
        }
    }

    // MARK: Intents

    func start() {
        isChoosingUserType = true
    }

    func openVideo(for userType: UserType) {
        videoUserType = userType
    }

    /// Back from the video to "Who I am".
    func closeVideo() {
        videoUserType = nil
    }

    /// The video's forward button: onboarding is done.
    func finish() {
        markShown()
        if let videoUserType {
            userStore.setUserType(videoUserType)
        }
        showApp()
    }
}
