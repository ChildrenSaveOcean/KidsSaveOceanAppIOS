//
//  MapHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts `MapScreenView` as the root of the Map tab's navigation controller
/// (replaces `MapViewController`). Handles what still lives in UIKit: the
/// hidden navigation bar, pushing the letter tracker, presenting an action's
/// web page, and the high-score notification.
final class MapHostingController: UIHostingController<AppEnvironmentRoot<MapScreenView>> {

    private let state: MapScreenState

    /// Segment shown each time the tab appears. Deep links set it: the Home
    /// card picks the map, a new-high-score notification the top 10.
    var defaultSegment: MapSegment = .map {
        didSet { state.segment = defaultSegment }
    }

    init(env: AppEnvironment = AppEnvironment.current) {
        let state = MapScreenState()
        self.state = state
        super.init(rootView: AppEnvironmentRoot(env: env, content: MapScreenView(state: state)))
        rootView.content.onEnterLetter = { [weak self] in self?.enterLetter() }
        rootView.content.onOpenAction = { [weak self] action in self?.open(action) }
        rootView.content.onHighScoreSeen = { [weak self] in self?.highScoreSeen() }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        state.segment = defaultSegment
        refreshBadges()
    }

    private func enterLetter() {
        navigationController?.pushViewController(LetterTrackerViewController.instantiate(), animated: true)
    }

    private func open(_ action: Action) {
        let webViewController = WebIntegrationViewController()
        present(webViewController, animated: true) {
            webViewController.webUrlString = action.link
        }
    }

    private func highScoreSeen() {
        clearNotifications()
        refreshBadges()
    }

    private func refreshBadges() {
        state.badges.refresh(notificationTargets)
    }
}

extension MapHostingController: @MainActor NotificationProtocol {

    var notificationTargets: [NotificationTarget] {
        [.newHighScore]
    }

    func updateViews() {
        refreshBadges()
    }
}
