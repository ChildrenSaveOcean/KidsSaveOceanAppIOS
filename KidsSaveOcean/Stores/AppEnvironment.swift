//
//  AppEnvironment.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import UIKit

/// Composition root: owns the Firebase client and the stores.
/// UIKit screens read `AppEnvironment.current`; SwiftUI views get the stores
/// from `@Environment`, injected with `.appEnvironment(_:)`. The `@main App`
/// (phase 7) will own this instance and inject it once on the `WindowGroup`.
@MainActor
final class AppEnvironment {

    static var current: AppEnvironment!

    let client: FirebaseClientProtocol
    let userStore: UserStore
    let campaignStore: CampaignStore
    let countriesStore: CountriesStore
    let policyStore: PolicyStore
    let locationStore: LocationStore
    let reachability: NetworkReachability
    let notificationStore: NotificationStore

    init(client: FirebaseClientProtocol,
         locationStore: LocationStore = LocationStore(),
         reachability: NetworkReachability = NetworkReachability(),
         notificationStore: NotificationStore = NotificationStore()) {
        self.client = client
        self.userStore = UserStore(client: client)
        self.campaignStore = CampaignStore(client: client)
        self.countriesStore = CountriesStore(client: client)
        self.policyStore = PolicyStore(client: client)
        self.locationStore = locationStore
        self.reachability = reachability
        self.notificationStore = notificationStore
    }

    /// Kicks off the initial one-shot loads.
    func loadAll() {
        Task { await userStore.load() }
        Task { await campaignStore.load() }
        Task { await countriesStore.load() }
        Task { await policyStore.load() }
    }

    /// Every user intent already saves; this just keeps the app alive until
    /// any queued write has finished.
    func flushUserSaves() {
        let application = UIApplication.shared
        let taskID = application.beginBackgroundTask(withName: "FlushUserSaves")
        Task {
            await userStore.flush()
            application.endBackgroundTask(taskID)
        }
    }
}
