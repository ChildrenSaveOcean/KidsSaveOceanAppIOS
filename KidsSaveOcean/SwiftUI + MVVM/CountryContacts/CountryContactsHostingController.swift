//
//  CountryContactsHostingController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts `CountryContactsView` in UIKit navigation (replaces
/// `CountryContactsViewController`) and pushes the address screen.
final class CountryContactsHostingController: UIHostingController<AppEnvironmentRoot<CountryContactsView>> {

    init(env: AppEnvironment = AppEnvironment.current) {
        super.init(rootView: AppEnvironmentRoot(env: env, content: CountryContactsView()))
        rootView.content.onSubmit = { [weak self] contact in self?.showDetails(for: contact) }
        title = "Country Contacts"
        navigationItem.titleView = Self.titleLabel("Country Contacts", color: .white)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private func showDetails(for contact: CountryContact?) {
        let details = UIHostingController(rootView: ContactDetailsView(contact: contact))
        details.title = ""
        navigationController?.pushViewController(details, animated: true)
    }

    /// The title style the UIKit screens used: SF Pro Text 20, shrinking to fit.
    static func titleLabel(_ text: String, color: UIColor) -> UILabel {
        let label = UILabel()
        label.attributedText = NSAttributedString(string: text, attributes: [
            .font: UIFont.proRegular20,
            .foregroundColor: color
        ])
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.5
        return label
    }
}
