//
//  WebViewProtocol.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI

@MainActor
protocol WebViewProtocol {
    var urlString: String { get set }
    /// Notifications cleared when the tab appears; none by default.
    var notificationTargets: [NotificationTarget] { get }
}

@MainActor
extension WebViewProtocol {

    var notificationTargets: [NotificationTarget] { [] }

    var body: some View {
        WebIntegrationView(urlString: urlString, clearing: notificationTargets)
            .navigationBarHidden(true)
    }
}
