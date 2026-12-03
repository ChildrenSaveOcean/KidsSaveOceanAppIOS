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
    /// with `@Environment(PolicyStore.self)` etc. `RootView` applies it once
    /// for the whole app; previews apply it themselves.
    func appEnvironment(_ env: AppEnvironment) -> some View {
        self
            .environment(env.userStore)
            .environment(env.campaignStore)
            .environment(env.countriesStore)
            .environment(env.policyStore)
            .environment(env.locationStore)
            .environment(env.reachability)
            .environment(env.notificationStore)
    }
}
