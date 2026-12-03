//
//  HeaderImage.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// Full-width decorative banner at the top of a screen, cropped to `height`.
///
/// The image fills an overlay of a fixed-height frame, so its aspect-filled
/// width never widens the layout around it (a plain `scaledToFill()` image
/// reports its overflowing width and pushes sibling content off screen).
struct HeaderImage: View {

    let name: String
    let height: CGFloat

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                Image(name)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .accessibilityHidden(true)
    }
}
