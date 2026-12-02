//
//  DashboardHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts `DashboardView` as the root of the Dashboard tab's navigation
/// controller (replaces `DashboardViewController`): hidden navigation bar,
/// the knob sweep on every appearance, "How?" routes, the help video, and
/// the Action Alert notification.
final class DashboardHostingController: UIHostingController<AppEnvironmentRoot<DashboardView>> {

    private let model: DashboardModel
    private let badges: NotificationBadges
    /// A task another screen asked to show (the Letter Tracker), applied
    /// after the appearance sweep so it wins.
    private var requestedTask: DashboardTask?
    private var isOnScreen = false

    init(env: AppEnvironment = AppEnvironment.current) {
        let clickPlayer = KnobClickPlayer()
        let model = DashboardModel(userStore: env.userStore) { clickPlayer.play(forTaskAt: $0) }
        let badges = NotificationBadges()
        self.model = model
        self.badges = badges
        super.init(rootView: AppEnvironmentRoot(env: env, content: DashboardView(model: model, badges: badges)))
        rootView.content.actions = DashboardActions(
            howTo: { [weak self] in self?.open($0) },
            openActionAlert: { [weak self] in self?.openActionAlert() },
            openHelpVideo: { [weak self] in self?.openHelpVideo() }
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.isHidden = true
        navigationController?.setStatusBarColor(.clear)
        refreshBadges()
        // Like the UIKit screen: the knob starts at the first task here and
        // sweeps (with clicks) to the first one not done yet once on screen.
        model.select(0)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        model.select(model.firstIncompleteIndex)
        if let requestedTask {
            model.select(requestedTask)
            self.requestedTask = nil
        }
        isOnScreen = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        isOnScreen = false
    }

    /// Shows `task` on the knob (used after recording a letter): right away
    /// when the Dashboard is on screen, otherwise once it has appeared.
    func showTask(_ task: DashboardTask) {
        if isOnScreen {
            model.select(task)
        } else {
            requestedTask = task
        }
    }

    // MARK: Routing

    private func open(_ howTo: DashboardModel.HowTo) {

        switch howTo {
        case .studentResources:
            tabBarController?.switchToStudentResourcesScreen()
        case .writeToWhere:
            push(HowToHostingController(page: .writeLetter))
        case .share:
            ShareKidsSaveOcean.share(target: self)
        case .policyToolkit:
            push(CreateNewEnvironmentPolicyViewController.instantiate())
        case .activist:
            push(HowToHostingController(page: .activist))
        }
    }

    private func push(_ viewController: UIViewController) {
        viewController.title = ""
        navigationController?.pushViewController(viewController, animated: true)
    }

    private func openHelpVideo() {
        navigationController?.pushViewController(WebPageHostingController.dashboardHelpVideo(), animated: true)
    }

    private func openActionAlert() {
        let alertViewController = WebPageHostingController.actionAlert()
        present(alertViewController, animated: true) { [weak self] in
            self?.updateViews()
        }
    }

    private func refreshBadges() {
        badges.refresh([.actionAlert])
    }
}

extension DashboardHostingController: @MainActor NotificationProtocol {

    func updateViews() {
        refreshBadges()
    }
}
