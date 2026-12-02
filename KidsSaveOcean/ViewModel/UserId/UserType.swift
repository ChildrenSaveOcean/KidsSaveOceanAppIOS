//
//  UserType.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 5/18/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation

enum UserType: Int, Codable, Sendable { // we can get from from Firebase, bit it will stay here temporary

    case student, teacher, other
}
