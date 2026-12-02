//
//  HowToHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts a `HowToView` page in UIKit navigation (replaces
/// `WriteToWhereViewController`, `ActivistViewContoller` and the Golden
/// Rules scene) and runs the page's buttons.
final class HowToHostingController: UIHostingController<HowToView> {

    init(page: HowToPage) {
        super.init(rootView: HowToView(page: page))
        rootView.onAction = { [weak self] in self?.perform($0) }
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

    private func perform(_ action: HowToPage.Action) {

        switch action {
        case .writeToWhere:
            navigationController?.pushViewController(CountryContactsHostingController(), animated: true)
        case .writeAboutWhat:
            navigationController?.pushViewController(WebPageHostingController.writeAboutWhat(), animated: true)
        case .goldenRules:
            navigationController?.pushViewController(HowToHostingController(page: .goldenRules), animated: true)
        case .activistToolkit:
            tabBarController?.switchToStudentResourcesScreen()
        }
    }
}
