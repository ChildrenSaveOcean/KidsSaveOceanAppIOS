//
//  WebPageHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// A web page opened from another screen: presented (the Action Alert, an
/// action's page from the map) or pushed (a notification link, "Write about
/// what?", the Dashboard help video, the Hijack Policy video). Replaces the
/// `WebIntegrationViewController` subclasses `AlertActionDashboardViewController`,
/// `ShowLinkWithClearNotificatinStatusViewController`,
/// `WriteAboutWhatViewController`, `DashboardHelpVideoViewController` and
/// `HijackPolicyVideoViewController`.
final class WebPageHostingController: UIHostingController<AppEnvironmentRoot<WebIntegrationView>> {

    enum Style {
        /// Presented on its own: no navigation bar.
        case presented
        /// Pushed with the white navigation bar and the system back button.
        case pushed
        /// Pushed with back and forward buttons for the page's history;
        /// Back leaves the screen once the page can't go back.
        case pushedWithHistory
    }

    private let style: Style

    /// - Parameter clearing: notifications cleared each time the page appears.
    init(urlString: String, style: Style, clearing targets: [NotificationTarget] = [],
         env: AppEnvironment = AppEnvironment.current) {

        self.style = style
        let content = WebIntegrationView(
            urlString: urlString,
            showsHistoryButtons: style == .pushedWithHistory,
            onAppear: {
                guard !targets.isEmpty else { return }
                NotificationController.shared.clearNotificationsWithTargets(targets)
            }
        )
        super.init(rootView: AppEnvironmentRoot(env: env, content: content))
        title = ""

        if style == .pushedWithHistory {
            rootView.content.onExit = { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        }
        if style != .presented {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            appearance.shadowColor = .clear
            navigationItem.standardAppearance = appearance
            navigationItem.scrollEdgeAppearance = appearance
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard style != .presented else { return }
        navigationController?.setNavigationBarHidden(false, animated: animated)
        navigationController?.setStatusBarColor(.white)
    }

    // MARK: Pages

    /// The live Action Alert; seeing it clears the Action Alert notification.
    static func actionAlert() -> WebPageHostingController {
        WebPageHostingController(urlString: Configuration.ServerPath.action_alert.string,
                                 style: .presented, clearing: [.actionAlert])
    }

    /// "Write about what?" from the letter How-to page.
    static func writeAboutWhat() -> WebPageHostingController {
        WebPageHostingController(urlString: Configuration.ServerPath.copy_of_write_letters_with_your_kid.string,
                                 style: .pushed)
    }

    /// "How does it work?" of the policy toolkit (also Sign Up's "Learn
    /// more"). The UIKit screen embedded this page over its whole view.
    static func hijackPolicyVideo() -> WebPageHostingController {
        WebPageHostingController(urlString: Configuration.ServerPath.hijackpolicy.string, style: .pushed)
    }

    /// The "?" help video on the Dashboard.
    static func dashboardHelpVideo() -> WebPageHostingController {
        WebPageHostingController(urlString: Configuration.ServerPath.dashboardtutorial.string,
                                 style: .pushedWithHistory)
    }
}
