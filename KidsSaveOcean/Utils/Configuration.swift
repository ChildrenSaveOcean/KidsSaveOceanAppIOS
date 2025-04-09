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
}
