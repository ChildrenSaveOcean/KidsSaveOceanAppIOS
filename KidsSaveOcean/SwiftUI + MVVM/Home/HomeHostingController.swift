//
//  HomeHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts `HomeView` as the root of the Home tab's navigation controller
/// (replaces `HomeTableViewController`). Keeps the UIKit-only duties of the
/// old controller: hidden navigation bar, routing from the cards, opening a
/// notification tapped before the tab bar existed, and clearing badges.
final class HomeHostingController: UIHostingController<AppEnvironmentRoot<HomeView>> {

    private let badges: NotificationBadges

    init(env: AppEnvironment = AppEnvironment.current) {
        let badges = NotificationBadges()
        self.badges = badges
        super.init(rootView: AppEnvironmentRoot(env: env, content: HomeView(badges: badges)))
        rootView.content.onSelect = { [weak self] item in self?.open(item) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Same calls as the UIKit Home: hide the bar here, show it for pushed screens.
        navigationController?.navigationBar.isHidden = true
        navigationController?.setStatusBarColor(.backgroundGray)
        refreshBadges()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(openNotificationTargetIfNeeded),
                           name: UIApplication.didBecomeActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(openNotificationTargetIfNeeded),
                           name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        let center = NotificationCenter.default
        center.removeObserver(self, name: UIApplication.didBecomeActiveNotification, object: nil)
        center.removeObserver(self, name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    // MARK: Routing

    private func open(_ item: HomeItem) {

        switch item {
        case .news:
            tabBarController?.switchToNewsAndMediaScreen()
        case .letters:
            push(WriteToWhereViewController.instantiate())
        case .policy:
            push(CreateNewEnvironmentPolicyViewController.instantiate())
        case .dashboard:
            tabBarController?.switchToDashboardScreen()
        case .map:
            tabBarController?.switchToMapScreen()
        case .shareLikeABoss:
            tabBarController?.showLink(Configuration.ServerPath.sharelikeaboss.string, clear: nil)
        }
    }

    /// Opens the policy toolkit on top of Home (used by the Dashboard's
    /// "Policy" how-to screen).
    func openPolicyToolkit() {
        push(CreateNewEnvironmentPolicyViewController.instantiate())
    }

    private func push(_ viewController: UIViewController) {
        viewController.title = ""
        navigationController?.pushViewController(viewController, animated: true)
    }

    // MARK: Notifications

    /// A notification tapped while the app was starting is saved and opened
    /// once Home is on screen.
    @objc private func openNotificationTargetIfNeeded() {

        if let notificationItem = UserDefaultsHelper.forceShowingNotificationItem {
            NotificationController.shared.openTargetViewController(for: notificationItem)
        }
        clearNotifications()
        refreshBadges()
    }

    private func refreshBadges() {
        badges.refresh(HomeItem.allBadgeTargets)
    }
}

extension HomeHostingController: @MainActor NotificationProtocol {

    var notificationTargets: [NotificationTarget] {
        [.unknown, .signatureCampaign]
    }

    func updateViews() {
        clearNotifications()
        refreshBadges()
    }
}
