//
//  HijackPolicy.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 10/7/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation

struct HijackPolicy: Codable, Sendable, Equatable, FirebaseKeyed {

    enum CodingKeys: String, CodingKey {
        case description, summary, votes
    }

    /// Firebase child key; not part of the payload.
    var id: String = ""
    let description: String
    let summary: String
    var votes: Int

    func keyed(_ key: String) -> HijackPolicy {
        var copy = self
        copy.id = key
        return copy
    }
}
