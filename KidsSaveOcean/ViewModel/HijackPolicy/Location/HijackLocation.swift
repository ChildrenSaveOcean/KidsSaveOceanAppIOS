//
//  HijackLocation.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 10/7/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation

struct HijackLocation: Codable, Sendable, Equatable, FirebaseKeyed {

    enum CodingKeys: String, CodingKey {
        case location
    }

    /// Firebase child key; not part of the payload.
    var id: String = ""
    let location: String

    func keyed(_ key: String) -> HijackLocation {
        var copy = self
        copy.id = key
        return copy
    }
}
