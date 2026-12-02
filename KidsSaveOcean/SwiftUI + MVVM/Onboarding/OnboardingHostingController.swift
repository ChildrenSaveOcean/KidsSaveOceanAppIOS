//
//  OnboardingHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// The window's root on first run: hosts `OnboardingView` and, when it
/// finishes, replaces itself with the tab bar.
final class OnboardingHostingController: UIHostingController<AppEnvironmentRoot<OnboardingView>> {

    init(env: AppEnvironment = AppEnvironment.current) {
        // The finish closure needs `self`, which exists only after init.
        weak var weakSelf: OnboardingHostingController?
        let model = OnboardingModel(userStore: env.userStore) { weakSelf?.showApp() }
        super.init(rootView: AppEnvironmentRoot(env: env, content: OnboardingView(model: model)))
        weakSelf = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private func showApp() {
        guard let window = view.window else { return }
        // Dismiss "Who I am" first so the old hierarchy goes away cleanly.
        dismiss(animated: false) {
            window.rootViewController = KSOTabViewController.instantiate()
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
        }
    }
}
