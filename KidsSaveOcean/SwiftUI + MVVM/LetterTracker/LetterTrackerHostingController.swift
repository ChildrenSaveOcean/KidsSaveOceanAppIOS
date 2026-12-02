//
//  LetterTrackerHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts `LetterTrackerView` in UIKit navigation (replaces
/// `LetterTrackerViewController`). After a letter is recorded it opens the
/// Dashboard and lights the letter task, as before.
final class LetterTrackerHostingController: UIHostingController<AppEnvironmentRoot<LetterTrackerView>> {

    init(env: AppEnvironment = AppEnvironment.current) {
        super.init(rootView: AppEnvironmentRoot(env: env, content: LetterTrackerView()))
        rootView.content.onFinished = { [weak self] in self?.goToDashboard() }
        navigationItem.titleView = CountryContactsHostingController.titleLabel("Letter Tracker", color: .black)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // The Map tab hides its bar; the tracker needs it for "Back".
        navigationController?.setNavigationBarHidden(false, animated: false)
    }

    private func goToDashboard() {

        guard let tabBarController else { return }
        tabBarController.refreshSelectedTab()
        tabBarController.switchToDashboardScreen()
        guard let dashboard: DashboardViewController = tabBarController.getSelectedTabMainViewController() else { return }
        // Same short delay as before, so the Dashboard has laid out its meter.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(10))
            if dashboard.meterPointer != nil {
                dashboard.switchTask2(self)
            }
        }
    }
}
