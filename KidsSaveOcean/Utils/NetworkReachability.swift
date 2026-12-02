//
//  NetworkReachability.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/7/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import Foundation
import Network
import Observation

/// Network reachability monitor. Owned by `AppEnvironment`; SwiftUI reads it
/// from `@Environment`, UIKit observes it with `trackObservation`.
@Observable
@MainActor
final class NetworkReachability {

    private(set) var isConnected: Bool = true

    @ObservationIgnored private let monitor = NWPathMonitor()

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            Task { @MainActor [weak self] in
                guard let self, self.isConnected != isConnected else { return }
                self.isConnected = isConnected
            }
        }
        monitor.start(queue: DispatchQueue(label: "NetworkReachabilityMonitor"))
    }

    deinit {
        monitor.cancel()
    }
}
