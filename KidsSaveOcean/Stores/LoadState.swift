//
//  LoadState.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

/// Lifecycle of a store's one-shot remote load.
enum LoadState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed(String)

    var isLoaded: Bool { self == .loaded }
}

extension LoadState {

    /// One state for a screen that needs several stores: failed if any
    /// failed, loaded only when all are loaded, otherwise loading.
    static func combined(_ states: LoadState...) -> LoadState {
        if let failed = states.first(where: { if case .failed = $0 { true } else { false } }) {
            return failed
        }
        return states.allSatisfy(\.isLoaded) ? .loaded : .loading
    }
}
