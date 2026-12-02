//
//  ReadableWidthContainer.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// Keeps a phone-shaped layout readable on wide displays such as the inner
/// screen of iPhone Duo (regular width): content is centred and capped at
/// `maxWidth`, while the background still fills the screen. In compact width
/// it is a pass-through, so the iPhone look is unchanged.
///
/// This is the single place for display-specific layout (e.g. future
/// iOS 27.1 reserved regions behind `if #available`), so screens don't carry
/// their own availability or device checks.
struct ReadableWidthContainer<Content: View>: View {

    static var defaultMaxWidth: CGFloat { 560 }

    var maxWidth: CGFloat = Self.defaultMaxWidth
    @ViewBuilder var content: Content

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        if horizontalSizeClass == .regular {
            content
                .frame(maxWidth: maxWidth)
                .frame(maxWidth: .infinity)
        } else {
            content
        }
    }
}

extension View {

    /// Wraps the view in a `ReadableWidthContainer`.
    func readableWidth(_ maxWidth: CGFloat = ReadableWidthContainer<Self>.defaultMaxWidth) -> some View {
        ReadableWidthContainer(maxWidth: maxWidth) { self }
    }
}
