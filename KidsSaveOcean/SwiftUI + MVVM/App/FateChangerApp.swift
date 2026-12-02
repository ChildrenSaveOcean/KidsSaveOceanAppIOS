//
//  FateChangerApp.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The app entry. `AppDelegate` still does app-wide setup (Firebase, the
/// stores, push); the window is SwiftUI: onboarding on first run, then the
/// tabs. Replaces `SceneDelegate`, `KSOTabViewController` and the storyboards.
@main
struct FateChangerApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            // `AppDelegate` creates the environment at launch, before the
            // window's content is built.
            RootView(env: AppEnvironment.current)
        }
    }
}

/// Onboarding until it has been shown, then the tabs. Owns the router and
/// the scene events `SceneDelegate` handled.
struct RootView: View {

    let env: AppEnvironment

    @State private var router = Router()
    @State private var launch: LaunchState
    @State private var onboarding: OnboardingModel
    @Environment(\.scenePhase) private var scenePhase

    init(env: AppEnvironment) {
        self.env = env
        let launch = LaunchState(showsOnboarding: !UserDefaultsHelper.isOnBoardingHasBeenShown())
        _launch = State(initialValue: launch)
        _onboarding = State(initialValue: OnboardingModel(userStore: env.userStore) {
            withAnimation { launch.showsOnboarding = false }
        })
    }

    var body: some View {
        Group {
            if launch.showsOnboarding {
                OnboardingView(model: onboarding)
            } else {
                MainTabView(env: env)
                    .transition(.opacity)
            }
        }
        .appEnvironment(env)
        .environment(router)
        .tint(Color("KidSaveOcean Blue"))
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                NotificationController.shared.processDeliveredNotifications()
                openSavedNotification()
                router.refreshSelectedTab()
            case .inactive:
                env.flushUserSaves()
            default:
                break
            }
        }
    }

    /// A notification tapped before the tabs existed is saved and opened
    /// once they are on screen (the UIKit Home did this).
    private func openSavedNotification() {
        guard !launch.showsOnboarding, let item = UserDefaultsHelper.forceShowingNotificationItem else { return }
        router.open(item)
    }
}

/// Whether the first-run onboarding is on screen.
@Observable
@MainActor
final class LaunchState {
    var showsOnboarding: Bool

    init(showsOnboarding: Bool) {
        self.showsOnboarding = showsOnboarding
    }
}

/// The five tabs. Tapping a tab returns it to its root, like the UIKit tab bar.
struct MainTabView: View {

    @Environment(Router.self) private var router
    @State private var dashboardModel: DashboardModel

    init(env: AppEnvironment) {
        let clickPlayer = KnobClickPlayer()
        _dashboardModel = State(initialValue: DashboardModel(userStore: env.userStore) {
            clickPlayer.play(forTaskAt: $0)
        })
    }

    var body: some View {
        @Bindable var router = router
        TabView(selection: Binding(get: { router.tab }, set: { router.userSelected($0) })) {
            TabStack(tab: .home) { HomeTab() }
                .tabItem { Label { Text("Home") } icon: { Image("HomeTabItem") } }
                .tag(AppTab.home)

            MediaView()
                .tabItem { Label { Text("Media") } icon: { Image(MediaView.tabIconImageName) } }
                .tag(AppTab.media)

            TabStack(tab: .dashboard) { DashboardTab(model: dashboardModel) }
                .tabItem { Label { Text("Dashboard") } icon: { Image("dashboardTabItem") } }
                .tag(AppTab.dashboard)

            ResourcesView(urlString: router.resourcesURL)
                .tabItem { Label { Text("Resources") } icon: { Image(ResourcesView.tabIconImageName) } }
                .tag(AppTab.resources)

            TabStack(tab: .map) { MapTab() }
                .tabItem { Label { Text("Map") } icon: { Image("MapTabItem") } }
                .tag(AppTab.map)
        }
        .sheet(item: $router.presented, onDismiss: { router.refreshSelectedTab() }) { page in
            PresentedPageView(page: page)
        }
        .onAppear {
            NotificationController.shared.router = router
            if let item = UserDefaultsHelper.forceShowingNotificationItem {
                router.open(item)
            }
        }
    }
}
