//
//  NotificationBadgeDot.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The small red "1" badge the UIKit cells added for a pending notification.
struct NotificationBadgeDot: View {

    var body: some View {
        Text(verbatim: "1")
            .font(.system(size: 13, weight: .regular))
            .foregroundStyle(.white)
            .frame(width: 20, height: 20)
            .background(Color.red, in: .circle)
            .accessibilityLabel("New")
    }
}
