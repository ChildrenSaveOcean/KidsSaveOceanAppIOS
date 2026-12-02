//
//  Color+App.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The app's shared colors (they were `UIColor` extensions).
extension Color {

    /// Light gray behind the Home cards.
    static let backgroundGray = Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255)

    /// The app's blue: buttons, tints, map pins.
    static let kidsSaveOceanBlue = Color(red: 31 / 255, green: 161 / 255, blue: 233 / 255)

    /// A random opaque color.
    static func random() -> Color {
        Color(red: .random(in: 0...1), green: .random(in: 0...1), blue: .random(in: 0...1))
    }
}
