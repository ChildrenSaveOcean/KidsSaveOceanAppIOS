//
//  Configuration.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/8/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import Foundation

class Configuration {

    static let appName = "FateChanger"
    static let appStoreUrl: URL? = URL(string: "https://apps.apple.com/us/app/1449177352")
    static let serverPathBase = "pederhill.wixsite.com/kids-save-ocean/"

    enum ServerPath: String {

        case hijackpolicy, studentresources, dashboardtutorial,
             action_alert = "action-alert",
             copy_of_write_letters_with_your_kid = "copy-of-write-letters-with-your-kid",
             sharelikeaboss, updates,
             fatechanger_resources = "fatechanger-resources",
             fatechangeryouthintro,
             video_test = "video-test"

        var string: String {
            return "https://" + serverPathBase + self.rawValue
        }
    }

}
