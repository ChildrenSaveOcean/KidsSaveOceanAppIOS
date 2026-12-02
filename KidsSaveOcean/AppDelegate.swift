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

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        FirebaseApp.configure()
        AppEnvironment.current = AppEnvironment(client: FirebaseClient())

        LocationService.shared.autorizeLocation(completionHandler: nil)
        
        KSOAuthorization.anonymousAuthorization {
            // Loads start after sign-in so the stores never race it with a
            // second anonymous sign-in.
            Task { @MainActor in AppEnvironment.current.loadAll() }
            CountriesService.shared.setup()
            HijackPLocationViewModel.fetchPolicyLocations()
            HijackPoliciesViewModel.fetchPolicies()
        }
        
        // MARK: - Check if user already opened the tutorial screen
        if UserDefaultsHelper.isOnBoardingHasBeenShown() {
            window?.rootViewController = KSOTabViewController.instantiate()
        } else {
            window?.rootViewController = KSOStartPageViewController.instantiate()
        }
        
        // MARK: all about notifications here and below:
        Messaging.messaging().delegate = self
        NotificationController.shared.requestAuthorization()
        
        application.registerForRemoteNotifications()
        
        // MARK: - Get notification if application was terminated
        let notificationInfo = launchOptions?[UIApplication.LaunchOptionsKey.remoteNotification] as? [AnyHashable: Any]
        NotificationController.shared.processNotification(with: notificationInfo)

        return true
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        NotificationController.shared.processDeliveredNotifications()
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        flushUserSaves(application)
    }

    func applicationWillTerminate(_ application: UIApplication) {
        flushUserSaves(application)
    }

    /// Every user intent already saves; this just keeps the app alive until
    /// any queued write has finished.
    private func flushUserSaves(_ application: UIApplication) {
        let taskID = application.beginBackgroundTask(withName: "FlushUserSaves")
        Task { @MainActor in
            await AppEnvironment.current.userStore.flush()
            application.endBackgroundTask(taskID)
        }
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
