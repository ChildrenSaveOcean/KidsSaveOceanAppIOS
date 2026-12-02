//
//  NewPolicyHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts `NewPolicyView` in UIKit navigation (replaces
/// `CreateNewEnvironmentPolicyViewController` and its storyboard) and opens
/// each row's screen.
final class NewPolicyHostingController: UIHostingController<NewPolicyView> {

    init() {
        super.init(rootView: NewPolicyView())
        rootView.onOpen = { [weak self] in self?.open($0) }
        title = ""
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setStatusBarColor(.clear)
    }

    private func open(_ item: NewPolicyItem) {

        let viewController: UIViewController
        switch item {
        case .howItWorks:
            viewController = WebPageHostingController.hijackPolicyVideo()
        case .follow7Steps:
            viewController = UIHostingController(rootView: Follow7StepsView())
        case .vote:
            let voteNow = UIHostingController(environmentRootFor: VoteNowView())
            voteNow.rootView.content.onVoted = { [weak voteNow] in
                voteNow?.navigationController?.popViewController(animated: true)
            }
            viewController = voteNow
        case .signUp:
            viewController = SignUpUpdateView.makeHostingController()
        case .multiplyImpact:
            viewController = UIHostingController(rootView: MultiplyImpactView())
        case .trackTheHijack:
            viewController = TrackTheHijackHostingController()
        }
        viewController.title = ""
        navigationController?.pushViewController(viewController, animated: true)
    }
}

/// Hosts `TrackTheHijackView` and runs its buttons.
final class TrackTheHijackHostingController: UIHostingController<AppEnvironmentRoot<TrackTheHijackView>> {

    init(env: AppEnvironment = AppEnvironment.current) {
        super.init(rootView: AppEnvironmentRoot(env: env, content: TrackTheHijackView()))
        rootView.content.onSpread = { [weak self] in
            guard let self else { return }
            ShareKidsSaveOcean.share(target: self)
        }
        rootView.content.onUpdate = { [weak self] in
            self?.navigationController?.pushViewController(SignUpUpdateView.makeHostingController(), animated: true)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
