//
//  AppDelegate.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 5/17/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import UIKit
import FirebaseMessaging
import Firebase

/// App-wide setup (Firebase, the stores, push). The window is SwiftUI:
/// `FateChangerApp` attaches this delegate with `@UIApplicationDelegateAdaptor`.
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        FirebaseApp.configure()
        AppEnvironment.current = AppEnvironment(client: FirebaseClient())

        AppEnvironment.current.locationStore.requestAuthorization()
        
        KSOAuthorization.anonymousAuthorization {
            // Loads start after sign-in so the stores never race it with a
            // second anonymous sign-in.
            Task { @MainActor in AppEnvironment.current.loadAll() }
        }
        
        // The window and first screen are set up in `FateChangerApp`.

        // MARK: all about notifications here and below:
        Messaging.messaging().delegate = self
        NotificationController.shared.requestAuthorization()
        
        application.registerForRemoteNotifications()
        
        // MARK: - Get notification if application was terminated
        let notificationInfo = launchOptions?[UIApplication.LaunchOptionsKey.remoteNotification] as? [AnyHashable: Any]
        NotificationController.shared.processNotification(with: notificationInfo)

        return true
    }
    
    // Becoming active and resigning active are scene events: see `RootView`.

    func applicationWillTerminate(_ application: UIApplication) {
        AppEnvironment.current.flushUserSaves()
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        NotificationController.shared.processNotification(with: userInfo)
        completionHandler(UIBackgroundFetchResult.newData)
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register for remote notifications: \(error.localizedDescription)")
    }
}

extension AppDelegate: MessagingDelegate {
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(fcmToken)")
        
        let dataDict = ["token": fcmToken]
        NotificationCenter.default.post(name: Notification.Name("FCMToken"), object: nil, userInfo: dataDict)
        
        messaging.subscribe(toTopic: "all")
    }
}
