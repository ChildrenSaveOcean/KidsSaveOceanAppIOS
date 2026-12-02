//
//  SceneDelegate.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import UIKit

/// Owns the app window. The iOS 27 SDK requires the scene life cycle;
/// app-wide setup (Firebase, stores, push) stays in `AppDelegate`.
/// Phase 7 replaces this with a SwiftUI `@main App`.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UserDefaultsHelper.isOnBoardingHasBeenShown()
            ? KSOTabViewController.instantiate()
            : KSOStartPageViewController.instantiate()
        window.makeKeyAndVisible()
        self.window = window
        // A tapped notification still reaches `NotificationController` through
        // its `UNUserNotificationCenterDelegate`, so connection options need no handling.
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        NotificationController.shared.processDeliveredNotifications()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        AppEnvironment.current.flushUserSaves()
    }
}
