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
