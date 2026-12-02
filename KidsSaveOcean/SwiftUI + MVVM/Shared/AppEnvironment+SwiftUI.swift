//
//  AppEnvironment+SwiftUI.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

extension View {

    /// Puts every store into the SwiftUI environment so views can read them
    /// with `@Environment(PolicyStore.self)` etc. New SwiftUI code never reads
    /// `AppEnvironment.current`.
    func appEnvironment(_ env: AppEnvironment) -> some View {
        self
            .environment(env.userStore)
            .environment(env.campaignStore)
            .environment(env.countriesStore)
            .environment(env.policyStore)
            .environment(env.locationStore)
            .environment(env.reachability)
    }
}

/// Root view for every `UIHostingController` during the hybrid UIKit period:
/// injects the stores once so hosted screens don't each have to.
struct AppEnvironmentRoot<Content: View>: View {

    let env: AppEnvironment
    var content: Content

    var body: some View {
        content.appEnvironment(env)
    }
}

extension UIHostingController {

    /// Hosts `view` with the stores of `env` in its environment.
    convenience init<Wrapped: View>(
        environmentRootFor view: Wrapped,
        env: AppEnvironment = AppEnvironment.current
    ) where Content == AppEnvironmentRoot<Wrapped> {
        self.init(rootView: AppEnvironmentRoot(env: env, content: view))
    }
}
