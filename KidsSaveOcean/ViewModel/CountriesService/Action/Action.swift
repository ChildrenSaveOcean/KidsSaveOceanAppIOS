//
//  Action.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/15/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation

struct Action: Codable, Sendable, Equatable {

    enum CodingKeys: String, CodingKey {
        case description = "action_description"
        case link = "action_link"
        case location = "action_location"
    }

    let description: String
    let link: String
    /// Country code the action belongs to.
    let location: String
}
