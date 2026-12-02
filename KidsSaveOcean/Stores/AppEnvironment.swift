//
//  AppEnvironment.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

/// Composition root: owns the Firebase client and the stores.
/// UIKit screens read `AppEnvironment.current` until the `@main App` (phase 7)
/// owns this instance and passes stores down via `.environment`.
@MainActor
final class AppEnvironment {

    static var current: AppEnvironment!

    let client: FirebaseClientProtocol
    let userStore: UserStore
    let campaignStore: CampaignStore
    let countriesStore: CountriesStore
    let policyStore: PolicyStore
    let locationStore: LocationStore

    init(client: FirebaseClientProtocol, locationStore: LocationStore = LocationStore()) {
        self.client = client
        self.userStore = UserStore(client: client)
        self.campaignStore = CampaignStore(client: client)
        self.countriesStore = CountriesStore(client: client)
        self.policyStore = PolicyStore(client: client)
        self.locationStore = locationStore
    }

    /// Kicks off the initial one-shot loads.
    func loadAll() {
        Task { await userStore.load() }
        Task { await campaignStore.load() }
        Task { await countriesStore.load() }
        Task { await policyStore.load() }
    }
}
