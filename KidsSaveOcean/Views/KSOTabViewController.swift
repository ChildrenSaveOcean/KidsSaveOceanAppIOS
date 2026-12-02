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

        delegate = self
        replaceTabsWithSwiftUIViews()
    }

    private func replaceTabsWithSwiftUIViews() {

        guard var viewControllers = self.viewControllers else { return }

        // Home, Dashboard and Map keep their storyboard navigation controllers (tab item,
        // bar style); only the root screen is SwiftUI.
        (viewControllers[0] as? UINavigationController)?.setViewControllers([HomeHostingController()], animated: false)
        (viewControllers[2] as? UINavigationController)?.setViewControllers([DashboardHostingController()], animated: false)
        (viewControllers[4] as? UINavigationController)?.setViewControllers([MapHostingController()], animated: false)

        let mediaVC = UIHostingController(environmentRootFor: MediaView())
        mediaVC.tabBarItem = UITabBarItem(title: "Media", image: UIImage(named: MediaView.tabIconImageName), tag: 1)
        viewControllers[1] = mediaVC

        let resourcesVC = UIHostingController(environmentRootFor: ResourcesView())
        resourcesVC.tabBarItem = UITabBarItem(title: "Resources", image: UIImage(named: ResourcesView.tabIconImageName), tag: 3)
        viewControllers[3] = resourcesVC

        self.setViewControllers(viewControllers, animated: false)
    }
}

extension KSOTabViewController: UITabBarControllerDelegate {

    // Moved from `HomeTableViewController`, which used to be the delegate.

    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        if tabBarController.selectedViewController == viewController,
            let webViewController = tabBarController.getSelectedTabMainViewController() as? WebIntegrationViewController {
            webViewController.refreshView()
        }
        return true
    }

    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        tabBarController.refreshSelectedTab()
        tabBarController.updateNotificationStatusOfSelectedViewController()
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
        navigationController.pushViewController(CountryContactsHostingController(), animated: true)
    }
    
    func switchToMapScreen() {
        getMapHostingController()?.defaultSegment = .map
    }

    func switchToHighScoreScreen() {
        getMapHostingController()?.defaultSegment = .top10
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
    
    private func getMapHostingController() -> MapHostingController? {
        self.selectedIndex = 4
        return getSelectedTabMainViewController()
    }
    
}
