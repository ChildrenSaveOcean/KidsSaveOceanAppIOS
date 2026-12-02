//
//  Router.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Observation

/// The five tabs, in tab bar order.
enum AppTab: Hashable, CaseIterable {
    case home
    case media
    case dashboard
    case resources
    case map
}

/// A web page pushed onto a tab's stack.
enum WebRoute: Hashable {
    /// A notification link or "Tips to share like a Boss"; seeing it clears
    /// `clearing`.
    case link(String, clearing: NotificationTarget?)
    /// "Write about what?" from the letter How-to page.
    case writeAboutWhat
    /// "How does it work?" of the policy toolkit, and Sign Up's "Learn more".
    case hijackPolicyVideo
    /// The Dashboard's "?" help video (with back/forward buttons).
    case dashboardHelpVideo

    var urlString: String {
        switch self {
        case .link(let link, _): link
        case .writeAboutWhat: Configuration.ServerPath.copy_of_write_letters_with_your_kid.string
        case .hijackPolicyVideo: Configuration.ServerPath.hijackpolicy.string
        case .dashboardHelpVideo: Configuration.ServerPath.dashboardtutorial.string
        }
    }

    /// Back and forward buttons for the page's own history.
    var showsHistoryButtons: Bool { self == .dashboardHelpVideo }

    var clearedTargets: [NotificationTarget] {
        if case .link(_, let target?) = self { return [target] }
        return []
    }
}

/// A screen pushed onto a tab's `NavigationStack`.
enum Route: Hashable {
    case howTo(HowToPage)
    case newPolicy
    case follow7Steps
    case multiplyImpact
    case trackTheHijack
    case voteNow
    case signUp
    case web(WebRoute)
    case countryContacts
    /// The chosen country's address (nil code: no country chosen).
    case contactDetails(code: String?)
    case letterTracker
}

/// A web page shown in a sheet over the tabs.
enum PresentedPage: Identifiable, Hashable {
    /// The live Action Alert; seeing it clears the Action Alert notification.
    case actionAlert
    /// An action's page, from a pin on the map.
    case actionPage(String)

    var id: Self { self }

    var urlString: String {
        switch self {
        case .actionAlert: Configuration.ServerPath.action_alert.string
        case .actionPage(let link): link
        }
    }

    var clearedTargets: [NotificationTarget] {
        self == .actionAlert ? [.actionAlert] : []
    }
}

/// App navigation as state: the selected tab, each tab's stack, the sheet,
/// and the requests deep links make of a tab's root screen. Replaces
/// `KSOTabViewController` and its `UITabBarController` helpers, which map
/// one to one onto the methods below, so notification handling stays one call.
@Observable
@MainActor
final class Router {

    var tab: AppTab = .home
    var paths: [AppTab: [Route]] = [:]
    var presented: PresentedPage?

    /// The Resources tab's page; "Activist toolkit" swaps in the student
    /// resources and it stays that way, as in the UIKit app.
    var resourcesURL = Configuration.ServerPath.fatechanger_resources.string

    /// The Map tab's segment each time it appears; deep links set it.
    private(set) var mapSegment: MapSegment = .map
    /// Counts `mapSegment` requests, so the visible Map applies a repeat too.
    private(set) var mapSegmentRequest = 0

    /// A task the Dashboard should show (after recording a letter).
    var dashboardTaskRequest: DashboardTask?

    /// Bumped when the selected tab's root should re-read its notifications
    /// (the UIKit `updateNotificationStatusOfSelectedViewController()`).
    private(set) var notificationRefresh = 0

    // MARK: Stacks

    func push(_ route: Route) {
        paths[tab, default: []].append(route)
    }

    func pop() {
        guard paths[tab]?.isEmpty == false else { return }
        paths[tab]?.removeLast()
    }

    func popToRoot(_ tab: AppTab) {
        paths[tab] = []
    }

    // MARK: Tabs

    /// A tap on a tab: like the UIKit tab bar delegate, the tab goes back to
    /// its root and re-reads its notifications.
    func userSelected(_ tab: AppTab) {
        self.tab = tab
        popToRoot(tab)
        refreshSelectedTab()
    }

    func refreshSelectedTab() {
        notificationRefresh += 1
    }

    // MARK: Deep links (the old `UITabBarController` helpers)

    func showHome() { tab = .home }

    func showNewsAndMedia() { tab = .media }

    func showDashboard() { tab = .dashboard }

    func showActionAlert() {
        tab = .dashboard
        presented = .actionAlert
        refreshSelectedTab()
    }

    func showResources() { tab = .resources }

    func showStudentResources() {
        resourcesURL = Configuration.ServerPath.studentresources.string
        tab = .resources
    }

    func showMap(_ segment: MapSegment) {
        mapSegment = segment
        mapSegmentRequest += 1
        tab = .map
    }

    /// Opens a web page on Home, like `showLink(_:clear:)`.
    func showLink(_ link: String, clearing target: NotificationTarget?) {
        tab = .home
        push(.web(.link(link, clearing: target)))
    }

    /// After a letter is recorded: back to the Map's root, then the Dashboard
    /// with the plastic letter task.
    func finishLetter() {
        popToRoot(tab)
        dashboardTaskRequest = .write_letter_about_plastic
        tab = .dashboard
    }

    /// Opens what a tapped notification points to.
    func open(_ notification: NotificationItem) {

        switch notification.target {
        case .policyChange:
            guard let link = notification.link else { return }
            showLink(link, clearing: notification.target)
        case .actionAlert:
            showActionAlert()
        case .newsAndMedia:
            showNewsAndMedia()
        case .newHighScore:
            showMap(.top10)
        case .signatureCampaign, .unknown:
            break
        }
    }
}
