//
//  Sharing.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import UIKit

/// Shows the app's share sheet (`ShareKidsSaveOcean`, with its link preview)
/// from whatever is on screen. SwiftUI's `ShareLink` can't carry that custom
/// activity item source.
@MainActor
enum Sharing {

    static func shareApp(text: String? = nil) {
        guard let presenter = topViewController() else { return }
        ShareKidsSaveOcean.share(target: presenter, text: text)
    }

    private static func topViewController() -> UIViewController? {
        var top = keyWindow?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }

    private static var keyWindow: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }
}
