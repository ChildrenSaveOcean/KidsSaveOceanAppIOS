//
//  SignUpUpdateView+Hosting.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import UIKit

extension SignUpUpdateView {

    /// The Sign Up & Update screen for UIKit navigation (replaces
    /// `SignUpUpdateViewController`). Wires "Learn more" and "Share" to the
    /// UIKit screens and share sheet the old controller used.
    @MainActor
    static func makeHostingController() -> UIViewController {

        let host = UIHostingController(environmentRootFor: SignUpUpdateView())
        host.rootView.content.onLearnMore = { [weak host] in
            host?.navigationController?.pushViewController(YouthInitiativeProcessViewController.instantiate(), animated: true)
        }
        host.rootView.content.onShare = { [weak host] in
            guard let host else { return }
            ShareKidsSaveOcean.share(
                target: host,
                text: "With this app (called FateChanger), kids might be able to force through environmental policies! Check it out..."
            )
        }
        return host
    }
}
