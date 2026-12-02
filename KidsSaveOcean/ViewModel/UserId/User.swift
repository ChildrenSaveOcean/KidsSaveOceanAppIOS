//
//  User.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 5/18/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation

struct User: Codable, Sendable {

    enum CodingKeys: String, CodingKey {

        // Dashboard tasks
        case localPolitics = "dash_joined_a_policy_hijack_campaign"
        case research = "dash_learn_about_problem"
        case protest = "dash_protest"
        case share = "dash_share"
        case writeLetterAboutClimate = "dash_wrote_a_letter_about_climate"
        case writeLetterAboutPlastic = "dash_wrote_a_letter_about_plastic"

        // Other properties
        case lettersWritten = "user_letters_written"
        case userType = "user_person_type"
        case hijackPolicySelected = "hijack_policy_selected"
        case signaturesPledged = "signatures_pledged"
        case locationId = "location_id"
        case campaign
    }

    var localPolitics: Bool = false
    var research: Bool = false
    var protest: Bool = false
    var share: Bool = false
    var startCampaign: Bool = false
    var writeLetterAboutClimate: Bool = false
    var writeLetterAboutPlastic: Bool = false
    var lettersWritten: Int = 0
    var userType: UserType = .student
    var hijackPolicySelected: String = ""
    var signaturesPledged: Int = 0
    var locationId: String = ""

    var campaign: UserCampaign?

    mutating func setTaskStatus(task: DashboardTask, value: Bool) {
        switch task {
        case .research:
            self.research = value

        case.share:
            self.share = value

        case .local_politics:
            self.localPolitics = value

        case .protest:
            self.protest = value
            
        case .write_letter_about_plastic:
            self.writeLetterAboutPlastic = value
            
        case .write_letter_about_climate:
            self.writeLetterAboutClimate = value
            
        default:
            break
        }
    }

    func getTaskStatus(_ task: DashboardTask) -> Bool {
        switch task {
        case .research:
            return self.research

        case.share:
            return self.share

        case .local_politics:
            return self.localPolitics

        case .protest:
            return self.protest
            
        case .write_letter_about_plastic:
            return self.writeLetterAboutPlastic
            
        case .write_letter_about_climate:
            return self.writeLetterAboutClimate
            
        default:
            return false
        }
    }

    static func getDashboardTasks() -> [DashboardTask] {
       return DashboardTask.allCases
    }

    static func getDashboardTaskTitles() -> [String] {
       return DashboardTask.allCases.map { $0.title }
    }
}
