//
//  NetworkReachability.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/7/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import Foundation
import Network
import Combine

// Observable network reachability monitor

@MainActor
class NetworkReachability: ObservableObject {
    
    static let shared = NetworkReachability()

    @Published private(set) var isConnected: Bool = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkReachabilityMonitor")

    private init() {
        startMonitoring()
    }

    private func startMonitoring() {

        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isConnected = path.status == .satisfied
            }
        }

        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
