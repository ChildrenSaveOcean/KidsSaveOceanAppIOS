//
//  UserTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("User model")
struct UserTests {

    @Test("decodes from a Firebase dictionary")
    func decode() throws {

        let user = try #require(User(with: Fixtures.userDict(overrides: [
            "dash_joined_a_policy_hijack_campaign": true,
            "dash_learn_about_problem": true,
            "dash_share": true,
            "dash_wrote_a_letter_about_climate": true,
            "user_letters_written": 4,
            "user_person_type": 1,
            "hijack_policy_selected": "hijack_policy_03",
            "signatures_pledged": 12,
            "location_id": "loc_42",
            "campaign": Fixtures.userCampaignDict(overrides: [
                "campaign_id": "camp_1",
                "signatures_collected": 7
            ])
        ])))

        #expect(user.localPolitics == true)
        #expect(user.research == true)
        #expect(user.protest == false)
        #expect(user.share == true)
        #expect(user.writeLetterAboutClimate == true)
        #expect(user.writeLetterAboutPlastic == false)
        #expect(user.lettersWritten == 4)
        #expect(user.userType == .teacher)
        #expect(user.hijackPolicySelected == "hijack_policy_03")
        #expect(user.signaturesPledged == 12)
        #expect(user.locationId == "loc_42")
        #expect(user.campaign?.id == "camp_1")
        #expect(user.campaign?.signaturesCollected == 7)
    }

    @Test("encodes back to the Firebase field names")
    func encode() throws {

        var user = User()
        user.localPolitics = true
        user.writeLetterAboutClimate = true
        user.lettersWritten = 9
        user.userType = .other
        user.hijackPolicySelected = "hijack_policy_07"
        user.signaturesPledged = 3
        user.locationId = "loc_9"

        let dict = try #require(user.dictionaryRepresentation)
        #expect(dict["dash_joined_a_policy_hijack_campaign"] as? Bool == true)
        #expect(dict["dash_wrote_a_letter_about_climate"] as? Bool == true)
        #expect(dict["user_letters_written"] as? Int == 9)
        #expect(dict["user_person_type"] as? Int == 2)
        #expect(dict["hijack_policy_selected"] as? String == "hijack_policy_07")
        #expect(dict["signatures_pledged"] as? Int == 3)
        #expect(dict["location_id"] as? String == "loc_9")
        // startCampaign is intentionally not part of CodingKeys.
        #expect(dict["startCampaign"] == nil)
    }
}

@Suite("User dashboard task status")
struct UserTaskStatusTests {

    @Test("setTaskStatus / getTaskStatus round-trip for each mapped task",
          arguments: [
            DashboardTask.research,
            .share,
            .local_politics,
            .protest,
            .write_letter_about_plastic,
            .write_letter_about_climate
          ])

    func taskStatusRoundTrip(_ task: DashboardTask) {

        var user = User()
        #expect(user.getTaskStatus(task) == false)
        user.setTaskStatus(task: task, value: true)
        #expect(user.getTaskStatus(task) == true)
        user.setTaskStatus(task: task, value: false)
        #expect(user.getTaskStatus(task) == false)
    }

    @Test("Unmapped tasks always report false")
    func unmappedTasksAreFalse() {

        var user = User()
        #expect(user.getTaskStatus(.hijack_policy_selected) == false)
        #expect(user.getTaskStatus(.campaign) == false)
        user.setTaskStatus(task: .campaign, value: true)
        #expect(user.getTaskStatus(.campaign) == false)
    }
}

@Suite("UserType raw values")
struct UserTypeTests {

    @Test("raw values are stable")
    func rawValues() {

        #expect(UserType.student.rawValue == 0)
        #expect(UserType.teacher.rawValue == 1)
        #expect(UserType.other.rawValue == 2)
    }
}
