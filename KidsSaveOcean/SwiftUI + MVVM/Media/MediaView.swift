//
//  MediaView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI

struct MediaView: View, TabViewProtocol, WebViewProtocol {

    static let tabIconImageName = "NewsTabItem"
    var urlString: String = Configuration.ServerPath.updates.string
    var notificationTargets: [NotificationTarget] = [.newsAndMedia, .policyChange]
}
