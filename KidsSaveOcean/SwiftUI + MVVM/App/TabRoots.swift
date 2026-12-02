//
//  TabRoots.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// A tab's `NavigationStack`, bound to the router's path for that tab.
struct TabStack<Root: View>: View {

    let tab: AppTab
    @ViewBuilder let root: Root

    @Environment(Router.self) private var router

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: Binding(
            get: { router.paths[tab] ?? [] },
            set: { router.paths[tab] = $0 }
        )) {
            root
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { RouteDestination(route: $0) }
        }
    }
}

// MARK: - Home

/// The Home tab's root: the cards, their routes, and the badges.
struct HomeTab: View {

    @Environment(Router.self) private var router
    @Environment(NotificationStore.self) private var notifications

    /// Seen as soon as Home shows them (the UIKit Home's targets).
    private static let clearedTargets: [NotificationTarget] = [.unknown, .signatureCampaign]

    var body: some View {
        HomeView(onSelect: open)
            .onAppear { notifications.removeExpired() }
            .onChange(of: router.notificationRefresh) {
                guard router.tab == .home else { return }
                notifications.clear(Self.clearedTargets)
                notifications.removeExpired()
            }
    }

    private func open(_ item: HomeItem) {
        switch item {
        case .news: router.showNewsAndMedia()
        case .letters: router.push(.howTo(.writeLetter))
        case .policy: router.push(.newPolicy)
        case .dashboard: router.showDashboard()
        case .map: router.showMap(.map)
        case .shareLikeABoss: router.showLink(Configuration.ServerPath.sharelikeaboss.string, clearing: nil)
        }
    }
}

// MARK: - Dashboard

/// The Dashboard tab's root: the knob sweep on every appearance, "How?"
/// routes, the help video, the Action Alert and its badge.
struct DashboardTab: View {

    let model: DashboardModel

    @Environment(Router.self) private var router
    @Environment(NotificationStore.self) private var notifications
    @State private var isOnScreen = false

    var body: some View {
        DashboardView(model: model, actions: DashboardActions(
            howTo: open,
            openActionAlert: { router.presented = .actionAlert },
            openHelpVideo: { router.push(.web(.dashboardHelpVideo)) }
        ))
        .onAppear {
            isOnScreen = true
            notifications.removeExpired()
            // Like the UIKit screen: the knob starts at the first task and
            // sweeps (with clicks) to the first one not done yet, once on screen.
            model.select(0)
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                guard isOnScreen else { return }
                model.select(model.firstIncompleteIndex)
                showRequestedTask()
            }
        }
        .onDisappear { isOnScreen = false }
        .onChange(of: router.dashboardTaskRequest) {
            if isOnScreen { showRequestedTask() }
        }
        .onChange(of: router.notificationRefresh) {
            if router.tab == .dashboard { notifications.removeExpired() }
        }
    }

    /// A task another screen asked for (the Letter Tracker) wins over the sweep.
    private func showRequestedTask() {
        guard let task = router.dashboardTaskRequest else { return }
        model.select(task)
        router.dashboardTaskRequest = nil
    }

    private func open(_ howTo: DashboardModel.HowTo) {
        switch howTo {
        case .studentResources: router.showStudentResources()
        case .writeToWhere: router.push(.howTo(.writeLetter))
        case .share: Sharing.shareApp()
        case .policyToolkit: router.push(.newPolicy)
        case .activist: router.push(.howTo(.activist))
        }
    }
}

// MARK: - Map

/// The Map tab's root: the segment deep links ask for, "Enter your letter",
/// an action's page, and the high-score badge.
struct MapTab: View {

    @Environment(Router.self) private var router
    @Environment(NotificationStore.self) private var notifications
    @State private var state = MapScreenState()

    var body: some View {
        MapScreenView(
            state: state,
            onEnterLetter: { router.push(.letterTracker) },
            onOpenAction: { router.presented = .actionPage($0.link) },
            onHighScoreSeen: { notifications.clear([.newHighScore]) }
        )
        .onAppear {
            state.segment = router.mapSegment
            notifications.removeExpired()
        }
        .onChange(of: router.mapSegmentRequest) {
            state.segment = router.mapSegment
        }
        .onChange(of: router.notificationRefresh) {
            if router.tab == .map { notifications.removeExpired() }
        }
    }
}

// MARK: - Sheets

/// A web page shown in a sheet (the Action Alert, an action's page).
struct PresentedPageView: View {

    let page: PresentedPage

    var body: some View {
        WebIntegrationView(urlString: page.urlString, showsHistoryButtons: false, clearing: page.clearedTargets)
    }
}
