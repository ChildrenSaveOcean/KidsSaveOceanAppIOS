//
//  LocationStore.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import CoreLocation
import Observation

/// Location permission and the last known device location.
/// Replaces `LocationService.shared`.
@Observable
@MainActor
final class LocationStore: NSObject {

    private(set) var isAuthorized = false

    @ObservationIgnored private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        isAuthorized = Self.authorized(manager.authorizationStatus)
    }

    /// Last known location, or `nil` without permission.
    var currentLocation: CLLocation? {
        isAuthorized ? manager.location : nil
    }

    /// Asks for when-in-use permission the first time; later calls do nothing.
    func requestAuthorization() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
    }

    private static func authorized(_ status: CLAuthorizationStatus) -> Bool {
        status == .authorizedAlways || status == .authorizedWhenInUse
    }
}

extension LocationStore: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.isAuthorized = Self.authorized(status)
        }
    }
}
