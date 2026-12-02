//
//  KSOTabViewController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 6/6/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import UIKit
import SwiftUI

class KSOTabViewController: UITabBarController, Instantiatable {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        replaceTabsWithSwiftUIViews()
    }

    private func replaceTabsWithSwiftUIViews() {

        guard var viewControllers = self.viewControllers else { return }

        let mediaVC = UIHostingController(environmentRootFor: MediaView())
        mediaVC.tabBarItem = UITabBarItem(title: "Media", image: UIImage(named: MediaView.tabIconImageName), tag: 1)
        viewControllers[1] = mediaVC

        let resourcesVC = UIHostingController(environmentRootFor: ResourcesView())
        resourcesVC.tabBarItem = UITabBarItem(title: "Resources", image: UIImage(named: ResourcesView.tabIconImageName), tag: 3)
        viewControllers[3] = resourcesVC

        self.setViewControllers(viewControllers, animated: false)
    }
}

extension UITabBarController {
    
    func switchToHomeScreen() {
        self.selectedIndex = 0
    }
    
    func switchToNewsAndMediaScreen() {
        self.selectedIndex = 1
    }
    
    func switchToDashboardScreen() {
        self.selectedIndex = 2
    }
    
    func switchToActionAlertScreen() {
        self.selectedIndex = 2
        let alertActionVC = AlertActionDashboardViewController()
        present(alertActionVC, animated: true) {
            self.updateNotificationStatusOfSelectedViewController()
        }
    }
    
    func switchToResourcesScreen() {
        self.selectedIndex = 3
    }
    
    func switchToStudentResourcesScreen() {
        switchToResourcesScreen()

        // The SwiftUI tabs are hosted directly, not inside a navigation controller.
        if let hostingVC = selectedViewController as? UIHostingController<AppEnvironmentRoot<ResourcesView>> {
            hostingVC.rootView.content = ResourcesView(
                urlString: Configuration.ServerPath.studentresources.string
            )
        }
    }
    
    func switchToCountryContactsScreen() {
        guard let navigationController = getNavigationController() else {return}
        navigationController.pushViewController(CountryContactsViewController.instantiate(), animated: true)
    }
    
    func switchToMapScreen() {
        getMapViewController()?.segmentControlDefaultIndex = 0
    }
    
    func switchToHighScoreScreen() {
        getMapViewController()?.segmentControlDefaultIndex = 1
    }
    
    func getSelectedTabMainViewController<T: UIViewController>() -> T? {
        return (self.selectedViewController as? UINavigationController)?.viewControllers.first as? T
    }
    
    func showLink(_ link: String, clear target: NotificationTarget?) {
        
        switchToHomeScreen()
        let webViewController = ShowLinkWithClearNotificatinStatusViewController()
        webViewController.webUrlString = link
        guard let navigationController = getNavigationController() else {return}
        navigationController.pushViewController(webViewController, animated: true)
        if target != nil {
            webViewController.clearNotificationForTarget(target!)
        }
    }
    
    func refreshSelectedTab() {
        guard let selectedViewController = getSelectedTabMainViewController() else {return}
        getNavigationController()?.popToViewController(selectedViewController, animated: true)
    }
    
    func updateNotificationStatusOfSelectedViewController() {
        guard let selectedViewController = getSelectedTabMainViewController() as? NotificationProtocol else {return}
        selectedViewController.updateViews()
    }
    
    private func getNavigationController() -> UINavigationController? {
        return self.selectedViewController as? UINavigationController
    }
    
    private func getMapViewController() -> MapViewController? {
        self.selectedIndex = 4
        return getSelectedTabMainViewController()
    }
    
}
