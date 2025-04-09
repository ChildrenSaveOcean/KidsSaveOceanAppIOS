//
//  Configuration.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/8/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import UIKit

class Configuration {

    @MainActor
    static var keyWindow: UIWindow? {

        return UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })
    }

    static let appName = "FateChanger"
    static let appStoreUrl: URL? = URL(string: "https://apps.apple.com/us/app/1449177352")
    static let serverPathBase = "pederhill.wixsite.com/kids-save-ocean/"

    enum ServerPath: String {

        case change_fate = "change-fate",
             hijackpolicy, projects, studentresources, dashboardtutorial,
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
