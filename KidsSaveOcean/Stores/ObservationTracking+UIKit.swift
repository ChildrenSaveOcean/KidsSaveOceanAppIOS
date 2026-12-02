//
//  ObservationTracking+UIKit.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation

/// Calls `apply` now and again on the main actor whenever any observable
/// property it read changes. UIKit only tracks observation automatically from
/// iOS 18, so iOS 17 view controllers use this. Stops once `owner` deallocates.
@MainActor
func trackObservation<Owner: AnyObject & Sendable>(_ owner: Owner, _ apply: @escaping @MainActor @Sendable (Owner) -> Void) {

    withObservationTracking { [weak owner] in
        guard let owner else { return }
        apply(owner)
    } onChange: { [weak owner] in
        Task { @MainActor [weak owner] in
            guard let owner else { return }
            trackObservation(owner, apply)
        }
    }
}
